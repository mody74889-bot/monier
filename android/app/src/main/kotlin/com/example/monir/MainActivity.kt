package com.example.monir

import android.content.Context
import android.media.AudioManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onResume() {
        super.onResume()
        // Request audio focus for music playback
        val audioManager = getSystemService(Context.AUDIO_SERVICE) as AudioManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val audioAttributes = android.media.AudioAttributes.Builder()
                .setUsage(android.media.AudioAttributes.USAGE_MEDIA)
                .setContentType(android.media.AudioAttributes.CONTENT_TYPE_MUSIC)
                .build()
            val focusRequest = AudioManager.OnAudioFocusChangeListener { focusChange ->
                // Handle audio focus changes
                when (focusChange) {
                    AudioManager.AUDIOFOCUS_LOSS_TRANSIENT -> {
                        // Pause playback
                    }
                    AudioManager.AUDIOFOCUS_LOSS -> {
                        // Stop playback and release resources
                    }
                    AudioManager.AUDIOFOCUS_GAIN -> {
                        // Resume playback
                    }
                }
            }
        }
    }
}
