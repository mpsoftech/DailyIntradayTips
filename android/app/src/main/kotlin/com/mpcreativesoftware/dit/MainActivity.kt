package com.mpcreativesoftware.dit

import android.os.Bundle
import com.mpcreativesoftware.dit.BuildConfig
import com.google.firebase.database.FirebaseDatabase
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val root = if (BuildConfig.IS_LIVE) "Live" else "Dev"
        val status = if (BuildConfig.IS_LIVE) "Live" else "Dev"
        FirebaseDatabase.getInstance().getReference("$root/app_config/status").setValue(status)
    }
}
