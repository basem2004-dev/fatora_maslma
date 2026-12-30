package com.example.fatora

import com.google.firebase.appcheck.debug.InternalDebugSecretProvider
import com.google.firebase.components.Component
import com.google.firebase.components.ComponentRegistrar

// يسلّم رمز التجربة الذي مُرّر وقت البناء إلى App Check. تجده Firebase من خلال AndroidManifest.
class AppCheckTokenRegistrar : ComponentRegistrar, InternalDebugSecretProvider {
    override fun getComponents(): List<Component<*>> {
        val provider = Component.builder(InternalDebugSecretProvider::class.java)
            .name("fire-app-check-debug-secret")
            .factory { this }
            .build()
        return listOf(provider)
    }

    override fun getDebugSecret(): String = BuildConfig.APP_CHECK_DEBUG_TOKEN
}
