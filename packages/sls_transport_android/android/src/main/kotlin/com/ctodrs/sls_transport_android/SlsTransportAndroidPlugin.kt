package com.ctodrs.sls_transport_android

import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.hardware.usb.UsbConstants
import android.hardware.usb.UsbDevice
import android.hardware.usb.UsbEndpoint
import android.hardware.usb.UsbInterface
import android.hardware.usb.UsbManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import java.util.concurrent.Executors

/**
 * USB host transport for label printers.
 *
 * Finds devices that expose a USB printer-class interface (class 7) or come
 * from Zebra (vendor id 0x0A5F), asks the user for permission, and writes the
 * job with bulk OUT transfers (Android UsbManager / UsbDeviceConnection).
 *
 * Bluetooth Classic SPP methods (`bt*`) are handled by [BluetoothSpp].
 *
 * NOT verified against a real printer; see docs/PHASE2_REPORT_AR.md.
 */
class SlsTransportAndroidPlugin :
    FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware,
    PluginRegistry.RequestPermissionsResultListener {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context
    private val io = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private var bt: BluetoothSpp? = null
    private var activityBinding: ActivityPluginBinding? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, CHANNEL)
        bt = BluetoothSpp(context)
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        bt?.dispose()
        bt = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activityBinding = binding
        bt?.activity = binding.activity
        binding.addRequestPermissionsResultListener(this)
    }

    override fun onDetachedFromActivity() {
        activityBinding?.removeRequestPermissionsResultListener(this)
        activityBinding = null
        bt?.activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) =
        onAttachedToActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ): Boolean = bt?.onPermissionResult(requestCode, grantResults) ?: false

    private val usb: UsbManager
        get() = context.getSystemService(Context.USB_SERVICE) as UsbManager

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method.startsWith("bt") && bt?.handle(call, result) == true) return
        when (call.method) {
            "list" -> result.success(usb.deviceList.values.filter(::isCandidate).map(::describe))
            "requestPermission" -> requestPermission(call.argument<String>("device"), result)
            "write" -> write(
                call.argument<String>("device"),
                call.argument<ByteArray>("bytes"),
                call.argument<Int>("timeoutMs") ?: 10000,
                result,
            )
            else -> result.notImplemented()
        }
    }

    private fun isCandidate(d: UsbDevice): Boolean =
        d.vendorId == ZEBRA_VENDOR_ID || printerInterface(d) != null

    private fun printerInterface(d: UsbDevice): UsbInterface? =
        (0 until d.interfaceCount).map { d.getInterface(it) }
            .firstOrNull { it.interfaceClass == UsbConstants.USB_CLASS_PRINTER && bulkOut(it) != null }

    private fun anyBulkOutInterface(d: UsbDevice): UsbInterface? =
        (0 until d.interfaceCount).map { d.getInterface(it) }.firstOrNull { bulkOut(it) != null }

    private fun bulkOut(i: UsbInterface): UsbEndpoint? =
        (0 until i.endpointCount).map { i.getEndpoint(it) }.firstOrNull {
            it.type == UsbConstants.USB_ENDPOINT_XFER_BULK && it.direction == UsbConstants.USB_DIR_OUT
        }

    private fun describe(d: UsbDevice): Map<String, Any?> {
        val product = try { d.productName } catch (e: SecurityException) { null }
        val maker = try { d.manufacturerName } catch (e: SecurityException) { null }
        return mapOf(
            "device" to d.deviceName,
            "vendorId" to d.vendorId,
            "productId" to d.productId,
            "productName" to product,
            "manufacturer" to maker,
            "printerClass" to (printerInterface(d) != null),
            "hasPermission" to usb.hasPermission(d),
        )
    }

    private fun find(name: String?): UsbDevice? = usb.deviceList.values.firstOrNull { it.deviceName == name }

    private fun requestPermission(name: String?, result: MethodChannel.Result) {
        val device = find(name) ?: return result.error("not_found", "USB device $name not attached", null)
        if (usb.hasPermission(device)) return result.success(true)
        val action = "$ACTION_PERMISSION.${System.nanoTime()}"
        val receiver = object : BroadcastReceiver() {
            override fun onReceive(c: Context, intent: Intent) {
                context.unregisterReceiver(this)
                result.success(intent.getBooleanExtra(UsbManager.EXTRA_PERMISSION_GRANTED, false))
            }
        }
        val filter = IntentFilter(action)
        if (Build.VERSION.SDK_INT >= 33) {
            context.registerReceiver(receiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("UnspecifiedRegisterReceiverFlag")
            context.registerReceiver(receiver, filter)
        }
        // Explicit (package-scoped) intent; FLAG_MUTABLE so the system can add
        // EXTRA_PERMISSION_GRANTED (required from Android 12).
        val intent = Intent(action).setPackage(context.packageName)
        val flags = if (Build.VERSION.SDK_INT >= 31) PendingIntent.FLAG_MUTABLE else 0
        usb.requestPermission(device, PendingIntent.getBroadcast(context, 0, intent, flags))
    }

    private fun write(name: String?, bytes: ByteArray?, timeoutMs: Int, result: MethodChannel.Result) {
        if (bytes == null) return result.error("bad_args", "bytes missing", null)
        val device = find(name) ?: return result.error("not_found", "USB device $name not attached", null)
        if (!usb.hasPermission(device)) return result.error("no_permission", "USB permission not granted", null)
        val iface = printerInterface(device)
            ?: (if (device.vendorId == ZEBRA_VENDOR_ID) anyBulkOutInterface(device) else null)
            ?: return result.error("no_interface", "No printer-class bulk OUT interface", null)
        val endpoint = bulkOut(iface)!!
        io.execute {
            val conn = usb.openDevice(device)
            if (conn == null) {
                main.post { result.error("open_failed", "openDevice returned null", null) }
                return@execute
            }
            try {
                if (!conn.claimInterface(iface, true)) {
                    main.post { result.error("claim_failed", "claimInterface failed", null) }
                    return@execute
                }
                var offset = 0
                while (offset < bytes.size) {
                    val len = minOf(CHUNK, bytes.size - offset)
                    val n = conn.bulkTransfer(endpoint, bytes, offset, len, timeoutMs)
                    if (n <= 0) {
                        val sent = offset
                        main.post { result.error("write_failed", "bulkTransfer returned $n after $sent bytes", sent) }
                        return@execute
                    }
                    offset += n
                }
                val total = offset
                main.post { result.success(total) }
            } finally {
                conn.releaseInterface(iface)
                conn.close()
            }
        }
    }

    companion object {
        const val CHANNEL = "sls_transport_android"
        const val ZEBRA_VENDOR_ID = 0x0A5F
        const val ACTION_PERMISSION = "com.ctodrs.sls_transport_android.USB_PERMISSION"
        const val CHUNK = 16384
    }
}
