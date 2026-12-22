package com.example.aarongonzales01

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private val raceSpeech by lazy { RaceSpeechRecognizer(this) }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "racerealm/timing_speech")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "listen" -> raceSpeech.listen(result)
                    "cancel" -> {
                        raceSpeech.cancel()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        raceSpeech.permissionResult(requestCode)
    }

    override fun onStop() {
        raceSpeech.cancel()
        super.onStop()
    }

    override fun onDestroy() {
        raceSpeech.cancel()
        super.onDestroy()
    }
}
