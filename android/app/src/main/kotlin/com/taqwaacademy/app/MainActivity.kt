package com.taqwaacademy.app

import android.os.Bundle
import androidx.activity.enableEdgeToEdge
import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Backward-compatible edge-to-edge for Android 15+ (Play recommendation).
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)
    }
}
