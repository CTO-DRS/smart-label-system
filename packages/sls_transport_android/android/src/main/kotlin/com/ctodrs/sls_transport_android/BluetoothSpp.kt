package com.ctodrs.sls_transport_android

import android.Manifest
import android.annotation.SuppressLint
import android.app.Activity
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothSocket
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import java.util.UUID
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.Executors

/**
 * Bluetooth Classic SPP (RFCOMM) transport for ESC/POS and TSPL printers.
 *
 * Paired devices come from BluetoothAdapter.getBondedDevices(); optional
 * discovery uses ACTION_FOUND. A job is written in chunks to the RFCOMM
 * socket of the Serial Port Profile UUID 00001101-0000-1000-8000-00805F9B34FB
 * (Android BluetoothDevice#createRfcommSocketToServiceRecord docs).
 * Runtime permissions: BLUETOOTH_CONNECT / BLUETOOTH_SCAN on Android 12+,
 * ACCESS_FINE_LOCATION for discovery on Android 8–11
 * (developer.android.com/develop/connectivity/bluetooth/bt-permissions).
 * BLE-only printers are not supported. NOT verified against a real printer.
 */
@SuppressLint("MissingPermission")
class BluetoothSpp(private val context: Context) {
    var activity: Activity? = null
    private val io = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private val sockets = ConcurrentHashMap<String, BluetoothSocket>()
    private var pendingPermission: MethodChannel.Result? = null

    private val adapter: BluetoothAdapter?
        get() = (context.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager)?.adapter

    fun handle(call: MethodCall, result: MethodChannel.Result): Boolean {
        when (call.method) {
            "btState" -> result.success(mapOf(
                "supported" to (adapter != null),
                "enabled" to (adapter?.isEnabled == true),
                "connectGranted" to granted(connectPermissions()),
                "scanGranted" to granted(scanPermissions()),
            ))
            "btRequestPermissions" -> requestPermissions(call.argument<Boolean>("scan") == true, result)
            "btPaired" -> paired(result)
            "btDiscover" -> discover(call.argument<Int>("timeoutMs") ?: 12000, result)
            "btConnect" -> connect(call.argument<String>("address"), call.argument<Int>("timeoutMs") ?: 10000, result)
            "btWrite" -> write(call, result)
            "btClose" -> { close(call.argument<String>("address")); result.success(null) }
            else -> return false
        }
        return true
    }

    private fun connectPermissions(): Array<String> =
        if (Build.VERSION.SDK_INT >= 31) arrayOf(Manifest.permission.BLUETOOTH_CONNECT) else emptyArray()

    private fun scanPermissions(): Array<String> =
        if (Build.VERSION.SDK_INT >= 31) {
            arrayOf(Manifest.permission.BLUETOOTH_SCAN, Manifest.permission.BLUETOOTH_CONNECT)
        } else {
            arrayOf(Manifest.permission.ACCESS_FINE_LOCATION)
        }

    private fun granted(perms: Array<String>): Boolean =
        perms.all { context.checkSelfPermission(it) == PackageManager.PERMISSION_GRANTED }

    private fun requestPermissions(scan: Boolean, result: MethodChannel.Result) {
        val perms = if (scan) scanPermissions() else connectPermissions()
        if (granted(perms)) return result.success(true)
        val a = activity ?: return result.error("no_activity", "No activity to ask for permissions", null)
        if (pendingPermission != null) return result.error("busy", "Permission request in progress", null)
        pendingPermission = result
        a.requestPermissions(perms, REQUEST_CODE)
    }

    /** From the plugin's RequestPermissionsResultListener. */
    fun onPermissionResult(code: Int, grants: IntArray): Boolean {
        if (code != REQUEST_CODE) return false
        val r = pendingPermission ?: return true
        pendingPermission = null
        r.success(grants.isNotEmpty() && grants.all { it == PackageManager.PERMISSION_GRANTED })
        return true
    }

    private fun describe(d: BluetoothDevice): Map<String, Any?> = mapOf(
        "address" to d.address,
        "name" to (try { d.name } catch (e: SecurityException) { null }),
        "type" to when (d.type) {
            BluetoothDevice.DEVICE_TYPE_CLASSIC -> "classic"
            BluetoothDevice.DEVICE_TYPE_LE -> "le"
            BluetoothDevice.DEVICE_TYPE_DUAL -> "dual"
            else -> "unknown"
        },
        "majorClass" to (d.bluetoothClass?.majorDeviceClass ?: 0),
        "bonded" to (d.bondState == BluetoothDevice.BOND_BONDED),
    )

    private fun ready(result: MethodChannel.Result, perms: Array<String>): BluetoothAdapter? {
        val a = adapter ?: run { result.error("unsupported", "No Bluetooth on this device", null); return null }
        if (!a.isEnabled) { result.error("disabled", "Bluetooth is off", null); return null }
        if (!granted(perms)) { result.error("no_permission", "Bluetooth permission not granted", null); return null }
        return a
    }

    private fun paired(result: MethodChannel.Result) {
        val a = ready(result, connectPermissions()) ?: return
        result.success(a.bondedDevices.map(::describe))
    }

    private fun discover(timeoutMs: Int, result: MethodChannel.Result) {
        val a = ready(result, scanPermissions()) ?: return
        val found = LinkedHashMap<String, Map<String, Any?>>()
        var done = false
        lateinit var receiver: BroadcastReceiver
        fun finish() {
            if (done) return
            done = true
            try { context.unregisterReceiver(receiver) } catch (e: IllegalArgumentException) {}
            a.cancelDiscovery()
            result.success(found.values.toList())
        }
        receiver = object : BroadcastReceiver() {
            override fun onReceive(c: Context, intent: Intent) {
                when (intent.action) {
                    BluetoothDevice.ACTION_FOUND -> deviceOf(intent)?.let { found[it.address] = describe(it) }
                    BluetoothAdapter.ACTION_DISCOVERY_FINISHED -> finish()
                }
            }
        }
        val filter = IntentFilter(BluetoothDevice.ACTION_FOUND).apply {
            addAction(BluetoothAdapter.ACTION_DISCOVERY_FINISHED)
        }
        if (Build.VERSION.SDK_INT >= 33) {
            context.registerReceiver(receiver, filter, Context.RECEIVER_EXPORTED)
        } else {
            @Suppress("UnspecifiedRegisterReceiverFlag")
            context.registerReceiver(receiver, filter)
        }
        if (a.isDiscovering) a.cancelDiscovery()
        if (!a.startDiscovery()) {
            done = true
            context.unregisterReceiver(receiver)
            return result.error("discovery_failed", "startDiscovery returned false", null)
        }
        main.postDelayed({ finish() }, timeoutMs.toLong())
    }

    private fun deviceOf(intent: Intent): BluetoothDevice? =
        if (Build.VERSION.SDK_INT >= 33) {
            intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE, BluetoothDevice::class.java)
        } else {
            @Suppress("DEPRECATION")
            intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE)
        }

    private fun connect(address: String?, timeoutMs: Int, result: MethodChannel.Result) {
        val a = ready(result, connectPermissions()) ?: return
        if (address == null || !BluetoothAdapter.checkBluetoothAddress(address)) {
            return result.error("bad_args", "Invalid Bluetooth address $address", null)
        }
        io.execute {
            sockets[address]?.let { if (it.isConnected) { main.post { result.success(true) }; return@execute } }
            close(address)
            a.cancelDiscovery() // discovery slows down connections (Android docs)
            val device = a.getRemoteDevice(address)
            val err = tryConnect(device, timeoutMs, secure = true)
                ?.let { tryConnect(device, timeoutMs, secure = false) }
            if (err == null) main.post { result.success(true) }
            else main.post { result.error("connect_failed", err, null) }
        }
    }

    /** Null on success, else the error text. Closes the socket on timeout. */
    private fun tryConnect(device: BluetoothDevice, timeoutMs: Int, secure: Boolean): String? {
        val s = try {
            if (secure) device.createRfcommSocketToServiceRecord(SPP_UUID)
            else device.createInsecureRfcommSocketToServiceRecord(SPP_UUID)
        } catch (e: IOException) { return e.message ?: "socket failed" }
        val watchdog = Runnable { try { s.close() } catch (e: IOException) {} }
        main.postDelayed(watchdog, timeoutMs.toLong())
        return try {
            s.connect()
            sockets[device.address] = s
            null
        } catch (e: IOException) {
            try { s.close() } catch (x: IOException) {}
            e.message ?: "connect failed"
        } finally {
            main.removeCallbacks(watchdog)
        }
    }

    private fun write(call: MethodCall, result: MethodChannel.Result) {
        val address = call.argument<String>("address") ?: return result.error("bad_args", "address missing", null)
        val bytes = call.argument<ByteArray>("bytes") ?: return result.error("bad_args", "bytes missing", null)
        val chunk = (call.argument<Int>("chunk") ?: 512).coerceIn(20, 65536)
        val pauseMs = (call.argument<Int>("chunkDelayMs") ?: 0).coerceIn(0, 1000).toLong()
        val timeoutMs = (call.argument<Int>("timeoutMs") ?: 10000).toLong()
        io.execute {
            val s = sockets[address]
            if (s == null || !s.isConnected) {
                main.post { result.error("not_connected", "Not connected to $address", 0) }
                return@execute
            }
            var offset = 0
            // A stalled write blocks; closing the socket unblocks it.
            val watchdog = Runnable { try { s.close() } catch (e: IOException) {} }
            try {
                val out = s.outputStream
                while (offset < bytes.size) {
                    val len = minOf(chunk, bytes.size - offset)
                    main.postDelayed(watchdog, timeoutMs)
                    out.write(bytes, offset, len)
                    out.flush()
                    main.removeCallbacks(watchdog)
                    offset += len
                    if (pauseMs > 0 && offset < bytes.size) Thread.sleep(pauseMs)
                }
                val total = offset
                main.post { result.success(total) }
            } catch (e: IOException) {
                main.removeCallbacks(watchdog)
                close(address)
                val sent = offset
                main.post { result.error("write_failed", "${e.message} after $sent bytes", sent) }
            }
        }
    }

    fun close(address: String?) {
        val s = sockets.remove(address ?: return) ?: return
        try { s.close() } catch (e: IOException) {}
    }

    fun dispose() {
        for (a in sockets.keys.toList()) close(a)
    }

    companion object {
        val SPP_UUID: UUID = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB")
        const val REQUEST_CODE = 0x5B7
    }
}
