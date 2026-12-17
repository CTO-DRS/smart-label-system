package com.ctodrs.sls_ocr_android

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.media.ExifInterface
import android.os.Handler
import android.os.Looper
import com.googlecode.tesseract.android.TessBaseAPI
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

/**
 * Offline OCR with Tesseract 5 (Tesseract4Android 4.9.0, Apache-2.0).
 *
 * `recognize {path, dataPath, languages, maxSide}` decodes the photo, applies
 * its EXIF rotation, scales it so the longer side is at most `maxSide`, runs
 * Tesseract (LSTM, automatic page segmentation) and returns
 * `{width, height, lines: [{text, left, top, width, height, confidence, block}]}`
 * in the coordinates of the image Tesseract saw. `dataPath` must contain
 * `tessdata/<lang>.traineddata` (downloaded by the app on request).
 *
 * Runs on a single background thread; one TessBaseAPI per call (it is not
 * thread-safe). NOT verified on a real phone; see docs/adr/0015.
 */
class SlsOcrAndroidPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var channel: MethodChannel
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, "sls_ocr_android")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "recognize" -> {
                val path = call.argument<String>("path")
                val dataPath = call.argument<String>("dataPath")
                val langs = call.argument<String>("languages") ?: "ara+eng"
                val maxSide = call.argument<Int>("maxSide") ?: 2400
                if (path == null || dataPath == null) {
                    result.error("args", "path and dataPath are required", null)
                    return
                }
                worker.execute {
                    try {
                        val out = recognize(path, dataPath, langs, maxSide)
                        main.post { result.success(out) }
                    } catch (e: OcrError) {
                        main.post { result.error(e.code, e.message, null) }
                    } catch (e: Throwable) {
                        main.post { result.error("failed", e.toString(), null) }
                    }
                }
            }
            "version" -> {
                val api = TessBaseAPI()
                try {
                    result.success(api.version)
                } finally {
                    api.recycle()
                }
            }
            else -> result.notImplemented()
        }
    }

    private class OcrError(val code: String, message: String) : Exception(message)

    private fun recognize(path: String, dataPath: String, langs: String, maxSide: Int): Map<String, Any> {
        for (l in langs.split('+')) {
            if (!File(dataPath, "tessdata/$l.traineddata").isFile) {
                throw OcrError("no_data", "missing $l.traineddata")
            }
        }
        val bitmap = loadBitmap(path, maxSide) ?: throw OcrError("image", "cannot decode $path")
        val api = TessBaseAPI()
        try {
            if (!api.init(dataPath, langs, TessBaseAPI.OEM_LSTM_ONLY)) {
                throw OcrError("init", "Tesseract init failed for $langs")
            }
            api.pageSegMode = TessBaseAPI.PageSegMode.PSM_AUTO
            api.setVariable("preserve_interword_spaces", "1")
            api.setImage(bitmap)
            api.getUTF8Text() // runs recognition
            val lines = ArrayList<Map<String, Any>>()
            val it = api.resultIterator ?: return mapOf(
                "width" to bitmap.width, "height" to bitmap.height, "lines" to lines,
            )
            val line = TessBaseAPI.PageIteratorLevel.RIL_TEXTLINE
            val blockLevel = TessBaseAPI.PageIteratorLevel.RIL_BLOCK
            var block = -1
            try {
                it.begin()
                do {
                    if (block < 0 || it.isAtBeginningOf(blockLevel)) block++
                    val text = it.getUTF8Text(line) ?: continue
                    val box = it.getBoundingBox(line) // left, top, right, bottom
                    lines.add(
                        mapOf(
                            "text" to text.trimEnd('\n', ' '),
                            "left" to box[0], "top" to box[1],
                            "width" to (box[2] - box[0]), "height" to (box[3] - box[1]),
                            "confidence" to it.confidence(line).toDouble(),
                            "block" to block,
                        ),
                    )
                } while (it.next(line))
            } finally {
                it.delete()
            }
            return mapOf("width" to bitmap.width, "height" to bitmap.height, "lines" to lines)
        } finally {
            api.recycle()
            bitmap.recycle()
        }
    }

    /** Decodes with subsampling, then applies the EXIF orientation. */
    private fun loadBitmap(path: String, maxSide: Int): Bitmap? {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(path, bounds)
        var sample = 1
        while (maxOf(bounds.outWidth, bounds.outHeight) / (sample * 2) >= maxSide) sample *= 2
        val opts = BitmapFactory.Options().apply {
            inSampleSize = sample
            inPreferredConfig = Bitmap.Config.ARGB_8888
        }
        val raw = BitmapFactory.decodeFile(path, opts) ?: return null
        val degrees = when (
            ExifInterface(path).getAttributeInt(ExifInterface.TAG_ORIENTATION, ExifInterface.ORIENTATION_NORMAL)
        ) {
            ExifInterface.ORIENTATION_ROTATE_90 -> 90f
            ExifInterface.ORIENTATION_ROTATE_180 -> 180f
            ExifInterface.ORIENTATION_ROTATE_270 -> 270f
            else -> 0f
        }
        val scale = minOf(1f, maxSide.toFloat() / maxOf(raw.width, raw.height))
        if (degrees == 0f && scale >= 1f) return raw
        val m = Matrix().apply {
            postScale(scale, scale)
            postRotate(degrees)
        }
        val out = Bitmap.createBitmap(raw, 0, 0, raw.width, raw.height, m, true)
        if (out !== raw) raw.recycle()
        return out
    }
}
