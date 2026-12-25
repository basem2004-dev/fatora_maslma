package com.example.fatora

import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import kotlinx.coroutines.CompletableDeferred

// تستضيف واجهة Flutter وتفتح منتقي ملفات أندرويد للنسخ الاحتياطي.
class MainActivity : FlutterActivity() {
    private var channel: FatoraChannel? = null
    private val backupRequest = 4081
    private var picker: CompletableDeferred<Uri?>? = null

    // نمرّر وسيلة تبادل الرسائل إلى القناة عند تشغيل محرّك Flutter.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        channel = FatoraChannel(this, messenger)
    }

    // نطلب إنشاء ملف للتصدير أو فتح ملف للاستيراد وننتظر نتيجة الاختيار.
    suspend fun selectBackupFile(create: Boolean): Uri? {
        // نسمح بطلب اختيار واحد فقط حتى نعرف لأي طلب تعود النتيجة.
        check(picker == null)
        val action = if (create) Intent.ACTION_CREATE_DOCUMENT else Intent.ACTION_OPEN_DOCUMENT
        val intent = Intent(action).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "application/json"
            if (create) {
                putExtra(Intent.EXTRA_TITLE, "Fatora-${System.currentTimeMillis()}.json")
            } else {
                type = "*/*"
                putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("application/json", "text/plain", "application/octet-stream"))
            }
        }
        // يتوقف الانتظار عند وصول النتيجة من أندرويد دون تجميد واجهة المستخدم.
        val selection = CompletableDeferred<Uri?>()
        picker = selection
        try {
            startActivityForResult(intent, backupRequest)
            return selection.await()
        } finally {
            picker = null
        }
    }

    // نعيد عنوان الملف أو null عند الإلغاء، ونترك الطلبات الأخرى لمحرّك Flutter.
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == backupRequest) {
            picker?.complete(if (resultCode == RESULT_OK) data?.data else null)
        } else {
            super.onActivityResult(requestCode, resultCode, data)
        }
    }

    // نفصل القناة حتى لا تستقبل طلبات بعد إغلاق المحرّك.
    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        channel?.close()
        channel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
