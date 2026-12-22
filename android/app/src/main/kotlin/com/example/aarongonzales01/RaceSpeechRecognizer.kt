package com.example.aarongonzales01

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import io.flutter.plugin.common.MethodChannel

internal class RaceSpeechRecognizer(private val activity: Activity) {
    private val handler = Handler(Looper.getMainLooper())
    private var reply: MethodChannel.Result? = null
    private var recognizer: SpeechRecognizer? = null
    private var requestingPermission = false
    private val deadline = Runnable { complete(error = "no_match") }

    fun listen(result: MethodChannel.Result) {
        if (reply != null || requestingPermission) {
            result.error("busy", null, null)
            return
        }
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
            !SpeechRecognizer.isOnDeviceRecognitionAvailable(activity)) {
            result.error("unavailable", null, null)
            return
        }

        reply = result
        if (activity.checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            requestingPermission = true
            activity.requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), MIC_REQUEST)
        } else {
            start(result)
        }
    }

    fun permissionResult(request: Int) {
        if (request != MIC_REQUEST) return
        requestingPermission = false
        val pending = reply ?: return
        if (activity.checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED) {
            start(pending)
        } else {
            complete(error = "permission")
        }
    }

    private fun start(pending: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            complete(error = "unavailable")
            return
        }
        try {
            val service = SpeechRecognizer.createOnDeviceSpeechRecognizer(activity)
            recognizer = service
            service.setRecognitionListener(object : RecognitionListener {
                override fun onResults(results: Bundle?) {
                    if (reply !== pending) return
                    val transcripts = results?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION).orEmpty()
                    complete(transcripts = transcripts)
                }

                override fun onError(error: Int) {
                    if (reply !== pending) return
                    complete(error = when (error) {
                        SpeechRecognizer.ERROR_INSUFFICIENT_PERMISSIONS -> "permission"
                        SpeechRecognizer.ERROR_LANGUAGE_NOT_SUPPORTED,
                        SpeechRecognizer.ERROR_LANGUAGE_UNAVAILABLE,
                        SpeechRecognizer.ERROR_NETWORK,
                        SpeechRecognizer.ERROR_NETWORK_TIMEOUT -> "unavailable"
                        SpeechRecognizer.ERROR_NO_MATCH,
                        SpeechRecognizer.ERROR_SPEECH_TIMEOUT -> "no_match"
                        else -> "audio"
                    })
                }

                override fun onReadyForSpeech(params: Bundle?) = Unit
                override fun onBeginningOfSpeech() = Unit
                override fun onRmsChanged(rmsdB: Float) = Unit
                override fun onBufferReceived(buffer: ByteArray?) = Unit
                override fun onEndOfSpeech() = Unit
                override fun onPartialResults(partialResults: Bundle?) = Unit
                override fun onEvent(eventType: Int, params: Bundle?) = Unit
            })
            val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
                putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
                putExtra(RecognizerIntent.EXTRA_LANGUAGE, "en-US")
                putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 3)
                putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, false)
                putExtra(RecognizerIntent.EXTRA_PREFER_OFFLINE, true)
            }
            handler.postDelayed(deadline, 8000)
            service.startListening(intent)
        } catch (_: SecurityException) {
            complete(error = "permission")
        } catch (_: UnsupportedOperationException) {
            complete(error = "unavailable")
        } catch (_: IllegalStateException) {
            complete(error = "audio")
        }
    }

    fun cancel() = complete()

    private fun complete(transcripts: List<String> = emptyList(), error: String? = null) {
        val pending = reply
        reply = null
        handler.removeCallbacks(deadline)
        recognizer?.destroy()
        recognizer = null
        if (error == null) pending?.success(transcripts.take(3)) else pending?.error(error, null, null)
    }

    private companion object {
        const val MIC_REQUEST = 7021
    }
}
