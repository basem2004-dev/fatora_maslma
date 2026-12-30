package com.abdellahshabat.fatora.data.gemini

import android.content.Context
import com.google.firebase.Firebase
import com.google.firebase.FirebaseApp
import com.google.firebase.ai.ai
import com.google.firebase.ai.type.GenerativeBackend
import com.google.firebase.ai.type.Schema
import com.google.firebase.ai.type.content
import com.google.firebase.ai.type.generationConfig
import com.google.firebase.appcheck.FirebaseAppCheck
import com.google.firebase.appcheck.debug.DebugAppCheckProviderFactory
import com.google.firebase.appcheck.playintegrity.PlayIntegrityAppCheckProviderFactory

// Sends the spoken text to Gemini through Firebase.
// إرسال كلام المستخدم إلى Gemini عن طريق Firebase.

class GeminiClient(
    private val context: Context,
    private val isTrialBuild: Boolean
) {

    companion object {
        private const val MODEL_NAME = "gemini-3.5-flash-lite"

        // Instructions followed by Gemini | التعليمات التي يتبعها Gemini
        private val INSTRUCTIONS = """
            أنت تستخرج معاملة مالية واحدة من كلام صاحب محل فلسطيني يحكي بالعامية.
            النص مكتوب من تسجيل صوتي، فقد تكون فيه أخطاء إملائية.

            type نوع المعاملة:
            - debt: أخذ العميل أغراضًا ولم يدفع. «سجّل على أبو أحمد 35 شيكل سكر»، «حط عالدفتر لرامي عشرين».
            - payment: دفع العميل من دين سابق. «سامي دفع عشرين من حسابه»، «محمد رجّعلي عشرة».
            - paid: اشترى العميل ودفع في نفس الوقت. «أم محمد اشترت خبز بعشرة ودفعت كاش».
            - إذا لم يتضح النوع فاجعله null. ذكر الاسم والمبلغ وحدهما لا يكفي.

            amount المبلغ بالشيكل أرقامًا فقط:
            - «خمسة وثلاثين» تصبح 35، و«عشرين ونص» تصبح 20.50، و«خمسين أغورة» تصبح 0.50.
            - لا تحسب ولا تخمّن. إذا لم يُذكر المبلغ فاجعله null.

            customerName اسم العميل كما ذُكر، مع الكنية مثل «أبو أحمد»، ومن دون حروف الجر. إذا لم يُذكر فاجعله null.

            product الأغراض أو الملاحظة فقط، من دون الاسم والمبلغ وطريقة الدفع. إذا لم تُذكر فاجعلها null.
        """.trimIndent()
    }

    // Fields returned by Gemini | البيانات المطلوبة من Gemini
    private val replySchema = Schema.obj(
        properties = mapOf(
            "type" to Schema.enumeration(
                values = listOf("debt", "payment", "paid"),
                nullable = true
            ),
            "amount" to Schema.string(nullable = true),
            "customerName" to Schema.string(nullable = true),
            "product" to Schema.string(nullable = true)
        )
    )

    // Connect to Firebase only when the first request is sent
    // الاتصال مع Firebase عند أول طلب فقط
    private val model by lazy {
        connect()

        Firebase.ai(backend = GenerativeBackend.googleAI()).generativeModel(
            modelName = MODEL_NAME,
            generationConfig = generationConfig {
                responseMimeType = "application/json"
                responseSchema = replySchema
            },
            systemInstruction = content { text(INSTRUCTIONS) }
        )
    }

    // Send the text and return the JSON reply
    // إرسال النص وإرجاع الرد بصيغة JSON
    suspend fun ask(text: String): String? {
        return model.generateContent(text).text
    }

    private fun connect() {

        // Firebase must be initialized once
        // يجب تهيئة Firebase مرة واحدة فقط
        if (FirebaseApp.getApps(context).isEmpty()) {
            FirebaseApp.initializeApp(context, FirebaseConfig.options)
        }

        // Trial builds use a debug token instead of Play Integrity
        // نسخة التجربة تستخدم رمز تجربة بدل Play Integrity
        val provider = if (isTrialBuild) {
            DebugAppCheckProviderFactory.getInstance()
        } else {
            PlayIntegrityAppCheckProviderFactory.getInstance()
        }

        FirebaseAppCheck.getInstance().installAppCheckProviderFactory(provider)
    }
}
