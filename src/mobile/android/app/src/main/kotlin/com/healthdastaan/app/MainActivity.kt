
package com.healthdastaan.app

import android.net.Uri
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.healthdastaan.app/clinical_file")
            .setMethodCallHandler { call, result ->
                if (call.method != "read") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val uri = call.arguments as? String
                if (uri == null || Uri.parse(uri).scheme != "content") {
                    result.error("BAD_REQUEST", null, null)
                    return@setMethodCallHandler
                }
                Thread {
                    val bytes = try {
                        readClinicalFile(Uri.parse(uri))
                    } catch (_: Exception) {
                        null
                    }
                    runOnUiThread {
                        if (bytes == null) result.error("BAD_REQUEST", null, null)
                        else result.success(bytes)
                    }
                }.start()
            }
    }

    private fun readClinicalFile(uri: Uri): ByteArray? {
        val limit = 5 * 1024 * 1024
        return contentResolver.openInputStream(uri)?.use { input ->
            val output = ByteArrayOutputStream()
            val buffer = ByteArray(8192)
            while (true) {
                val count = input.read(buffer)
                if (count < 0) break
                if (output.size() + count > limit) return null
                output.write(buffer, 0, count)
            }
            output.toByteArray()
        }
    }
}
