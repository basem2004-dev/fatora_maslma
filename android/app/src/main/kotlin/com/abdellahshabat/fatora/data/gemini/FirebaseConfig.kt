package com.abdellahshabat.fatora.data.gemini

import com.google.firebase.FirebaseOptions

// Firebase settings used to connect the app.
// إعدادات ربط التطبيق مع Firebase.

object FirebaseConfig {

    val options: FirebaseOptions = FirebaseOptions.Builder()
        .setApiKey("AIzaSyCxv3ZT3e6x7PCzaJOTvvxg5dF39A8PT6Q")
        .setApplicationId("1:414899760585:android:ab0507c02efb2b40378c18")
        .setGcmSenderId("414899760585")
        .setProjectId("fatora-a3388")
        .build()
}
