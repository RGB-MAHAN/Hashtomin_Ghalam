package com.hashtomin.ghalam

import android.speech.tts.TextToSpeech
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class MainActivity : FlutterActivity() {
    private var textToSpeech: TextToSpeech? = null
    private var ttsReady = false
    private var pendingText: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hashtomin/tts")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "speak" -> {
                        val text = call.argument<String>("text").orEmpty()
                        if (text.isBlank()) {
                            result.success(false)
                        } else if (ttsReady) {
                            result.success(speakNow(text))
                        } else {
                            pendingText = text
                            result.success(true)
                        }
                    }
                    "stop" -> {
                        pendingText = null
                        result.success(runCatching { textToSpeech?.stop() }.isSuccess)
                    }
                    "available" -> result.success(ttsReady)
                    else -> result.notImplemented()
                }
            }

        if (textToSpeech == null) {
            textToSpeech = TextToSpeech(this) { status ->
                if (status == TextToSpeech.SUCCESS) {
                    val engine = textToSpeech
                    var languageStatus = engine?.setLanguage(Locale("fa", "IR"))
                        ?: TextToSpeech.LANG_NOT_SUPPORTED
                    if (languageStatus == TextToSpeech.LANG_MISSING_DATA ||
                        languageStatus == TextToSpeech.LANG_NOT_SUPPORTED) {
                        languageStatus = engine?.setLanguage(Locale("fa"))
                            ?: TextToSpeech.LANG_NOT_SUPPORTED
                    }
                    ttsReady = languageStatus >= TextToSpeech.LANG_AVAILABLE
                    engine?.setSpeechRate(0.45f)
                    engine?.setPitch(1.0f)
                    if (ttsReady) {
                        pendingText?.let { speakNow(it) }
                        pendingText = null
                    }
                }
            }
        }
    }

    private fun speakNow(text: String): Boolean {
        val status = textToSpeech?.speak(
            text,
            TextToSpeech.QUEUE_FLUSH,
            null,
            "hashtomin-${System.currentTimeMillis()}"
        ) ?: TextToSpeech.ERROR
        return status != TextToSpeech.ERROR
    }

    override fun onDestroy() {
        runCatching { textToSpeech?.stop() }
        runCatching { textToSpeech?.shutdown() }
        textToSpeech = null
        ttsReady = false
        super.onDestroy()
    }
}
