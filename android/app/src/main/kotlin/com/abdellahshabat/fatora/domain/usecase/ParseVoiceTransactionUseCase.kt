package com.abdellahshabat.fatora.domain.usecase

import com.abdellahshabat.fatora.data.gemini.GeminiClient
import com.abdellahshabat.fatora.domain.util.VoiceReplyParser
import com.abdellahshabat.fatora.domain.util.VoiceTransaction
import kotlinx.coroutines.withTimeoutOrNull

// Handles the business logic for turning spoken text into a transaction.
// مسؤول عن تحويل كلام المستخدم إلى بيانات معاملة، ولا يحفظ أي شيء.

class ParseVoiceTransactionUseCase(
    private val geminiClient: GeminiClient
) {

    companion object {
        private const val TIMEOUT_MILLIS = 20_000L
    }

    suspend operator fun invoke(text: String): VoiceTransaction {

        // Validate spoken text.
        // التحقق من أن النص غير فارغ.
        require(text.isNotBlank()) {
            "Text cannot be empty"
        }

        // Ask Gemini and stop waiting after 20 seconds.
        // إرسال النص إلى Gemini والتوقف عن الانتظار بعد 20 ثانية.
        val reply = withTimeoutOrNull(TIMEOUT_MILLIS) {
            geminiClient.ask(text)
        }

        // Convert the reply into transaction details.
        // تحويل الرد إلى بيانات معاملة.
        return VoiceReplyParser.parse(
            checkNotNull(reply) { "Gemini did not reply" }
        )
    }
}
