package com.example.reward

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val channelName = "reward/network_diagnostics"
    private val executor = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method != "testAndroidHttps") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                executor.execute {
                    var connection: HttpURLConnection? = null
                    try {
                        connection = URL("https://bfehvjgegfomcosspueo.supabase.co/auth/v1/health")
                            .openConnection() as HttpURLConnection
                        connection.requestMethod = "GET"
                        connection.connectTimeout = 12000
                        connection.readTimeout = 12000
                        connection.setRequestProperty("Accept", "application/json")
                        connection.setRequestProperty("apikey", "sb_publishable_hjhicr61SMBvqKfVaB4oFg_i70pmsKS")
                        val status = connection.responseCode
                        val stream = if (status >= 400) connection.errorStream else connection.inputStream
                        val excerpt = stream?.bufferedReader()?.use { it.readText().take(140) } ?: ""
                        runOnUiThread {
                            result.success("Android HTTPS وصل إلى Supabase: HTTP $status" +
                                if (excerpt.isBlank()) "" else " — $excerpt")
                        }
                    } catch (e: Exception) {
                        runOnUiThread {
                            result.success("فشل اتصال Android الأصلي: ${e.javaClass.simpleName}: ${e.message ?: "لا تفاصيل"}")
                        }
                    } finally {
                        connection?.disconnect()
                    }
                }
            }
    }

    override fun onDestroy() {
        executor.shutdownNow()
        super.onDestroy()
    }
}
