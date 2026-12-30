package com.example.fatora

import android.net.Uri
import android.provider.OpenableColumns
import androidx.room.withTransaction
import com.abdellahshabat.fatora.data.backup.BackupManager
import com.abdellahshabat.fatora.data.database.FatoraDatabase
import com.abdellahshabat.fatora.data.database.entity.Customer
import com.abdellahshabat.fatora.data.database.entity.Transaction
import com.abdellahshabat.fatora.data.database.entity.TransactionType
import com.abdellahshabat.fatora.data.gemini.GeminiClient
import com.abdellahshabat.fatora.data.repository.CustomerRepository
import com.abdellahshabat.fatora.data.repository.TransactionRepository
import com.abdellahshabat.fatora.domain.usecase.*
import com.abdellahshabat.fatora.domain.util.ShekelConverter
import com.google.firebase.ai.type.QuotaExceededException
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.*

// يربط طلبات Flutter ببيانات التطبيق على الجهاز من خلال قناة واحدة.
class FatoraChannel(private val activity: MainActivity, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "fatora/room")
    private val scope = MainScope()
    private val context = activity.applicationContext
    // نفتح قاعدة البيانات ونجهّز المستودعات عند أول استخدام لها.
    private val database by lazy { FatoraDatabase.getInstance(context) }
    private val backups by lazy { BackupManager(database) }
    private var selectedBackup: Uri? = null
    private val customers by lazy { CustomerRepository(database.customerDao()) }
    private val transactions by lazy {
        TransactionRepository(database.transactionDao(), database.customerDao())
    }
    private val calculateBalance by lazy { CalculateBalanceUseCase(transactions) }
    private val parseVoiceTransaction by lazy {
        val isTrialBuild = BuildConfig.APP_CHECK_DEBUG_TOKEN.isNotEmpty()
        ParseVoiceTransactionUseCase(GeminiClient(context, isTrialBuild))
    }

    // نستقبل اسم العملية ومعطياتها ونعيد إلى Flutter نتيجة واحدة أو رسالة خطأ.
    init {
        channel.setMethodCallHandler { call, result ->
            scope.launch {
                try {
                    val response = execute(call)
                    result.success(response)
                } catch (e: CancellationException) {
                    // عند إغلاق الشاشة نسمح بإلغاء العملية بدل إرسال خطأ جديد للواجهة.
                    throw e
                } catch (e: ArithmeticException) {
                    result.error("amount", "المبلغ أكبر من الحد المسموح", null)
                } catch (e: Exception) {
                    val message = errorMessage(call.method, e)
                    result.error(call.method, message, null)
                }
            }
        }
    }

    // اختيار ملف يحتاج واجهة أندرويد، أما عمليات قاعدة البيانات فتعمل في الخلفية.
    private suspend fun execute(call: MethodCall): Any? {
        return when (call.method) {
            "exportBackup" -> exportBackup()
            "pickBackup" -> pickBackup()
            "importBackup" -> importBackup()
            "parseVoice" -> parseVoice(call)
            else -> withContext(Dispatchers.IO) {
                // عند فشل أي خطوة يتراجع Room عن كل تغييرات الطلب، مثل الحذف وحساب الرصيد.
                database.withTransaction { handle(call) }
            }
        }
    }

    // نعيد رسالة عربية تناسب العملية التي فشلت بدل عرض التفاصيل التقنية للمستخدم.
    private fun errorMessage(method: String, e: Exception): String {
        return when (method) {
            "exportBackup" -> "تعذّر حفظ النسخة. تحقق من المكان والمساحة المتاحة."
            "pickBackup" -> "تعذّر فتح الملف. اختر ملف نسخة فاتورة من جديد."
            "importBackup" -> "تعذّر استيراد النسخة. تحقق من الملف وإصداره. بقيت بياناتك كما هي."
            "parseVoice" -> if (e is QuotaExceededException) "وصلت خدمة التحليل إلى حدّها المجاني. أكمل البيانات يدويًا."
                            else "تعذّر تحليل المعاملة. أكمل البيانات يدويًا."
            "updateTransaction" -> "تعذّر تعديل المعاملة. تحقق من المبلغ وحالة العميل."
            "deleteTransaction" -> "تعذّر حذف المعاملة. تأكد من وجودها وأن العميل غير مؤرشف."
            else -> if (e is IllegalArgumentException) "تحقق من بيانات العميل والمبلغ"
                    else "تعذّر إتمام العملية على الجهاز"
        }
    }

    // ننتظر اختيار مكان الحفظ ثم نكتب نسخة من البيانات. الإلغاء يرجع false.
    private suspend fun exportBackup(): Boolean {
        val uri = activity.selectBackupFile(create = true) ?: return false
        require(uri.scheme == "content")
        withContext(Dispatchers.IO) {
            database.withTransaction { backups.exportBackup(context, uri) }
        }
        return true
    }

    // نحتفظ بعنوان الملف مؤقتًا ونعرض اسمه للمستخدم قبل قراءة محتواه.
    private suspend fun pickBackup(): String? {
        selectedBackup = null
        val uri = activity.selectBackupFile(create = false) ?: return null
        require(uri.scheme == "content")
        val name = withContext(Dispatchers.IO) {
            val columns = arrayOf(OpenableColumns.DISPLAY_NAME)
            context.contentResolver.query(uri, columns, null, null, null)?.use { cursor ->
                if (cursor.moveToFirst()) cursor.getString(0) else null
            }
        }
        selectedBackup = uri
        return name ?: "ملف النسخة الاحتياطية"
    }

    // نستخدم الملف المختار مرة واحدة ثم نحمّل البيانات الجديدة ضمن نفس عملية الاستيراد.
    private suspend fun importBackup(): Map<String, Any> {
        val uri = requireNotNull(selectedBackup)
        selectedBackup = null
        return withContext(Dispatchers.IO) {
            database.withTransaction {
                backups.importBackup(context, uri)
                loadData(restoring = true)
            }
        }
    }

    // نحلّل كلام المستخدم عبر Gemini خارج قاعدة البيانات، ونرجع ما فُهم منه دون حفظ أي معاملة.
    private suspend fun parseVoice(call: MethodCall): Map<String, Any?> {
        val text = requireNotNull(call.argument<String>("text"))
        val parsed = withContext(Dispatchers.IO) { parseVoiceTransaction(text) }
        return mapOf(
            "type" to parsed.type?.name?.lowercase(),
            "amount" to parsed.amount,
            "customerName" to parsed.customerName,
            "product" to parsed.product
        )
    }

    // يوجّه كل اسم قادم من Flutter إلى عملية العميل أو المعاملة المناسبة.
    private suspend fun handle(call: MethodCall): Any? {
        val id = call.argument<String>("customerId").orEmpty()
        val name = call.argument<String>("name").orEmpty()
        val phone = call.argument<String>("phone")

        when (call.method) {
            "load" -> return loadData()
            "deleteAllData" -> {
                database.transactionDao().deleteAllTransactions()
                database.customerDao().deleteAllCustomers()
            }
            "addCustomer" -> {
                val customer = AddCustomerUseCase(customers).invoke(name, phone)
                return customer.toMap(0L)
            }
            "updateCustomer" -> UpdateCustomerUseCase(customers).invoke(id, name, phone)
            "archive" -> ArchiveCustomerUseCase(customers, calculateBalance).invoke(id)
            "restore" -> RestoreCustomerUseCase(customers).invoke(id)
            "history" -> return transactions.getCustomerTransactions(id).map { it.toMap() }
            "allTransactions" -> return transactions.getAllTransactions().map { it.toMap() }
            "addTransaction" -> return addTransaction(id, call)
            "updateTransaction" -> return updateTransaction(id, call)
            "deleteTransaction" -> return deleteTransaction(call)
            else -> throw IllegalArgumentException()
        }
        return null
    }

    // يحدّد الباك صاحب المعاملة من رقمها. نرجع رصيده وآخر معاملتين للرئيسية بعد الحذف.
    private suspend fun deleteTransaction(call: MethodCall): Map<String, Any> {
        val transactionId = requireNotNull(call.argument<String>("transactionId")) {
            "Transaction ID is required"
        }
        val customerId = transactions.deleteTransaction(transactionId)
        val newBalance = calculateBalance(customerId)
        return mapOf(
            "transactionId" to transactionId,
            "customerId" to customerId,
            "balance" to newBalance,
            "recent" to transactions.getAllTransactions().take(2).map { it.toMap() }
        )
    }

    // نأخذ المعاملة الأصلية من سجل صاحبها ونغيّر الحقول القابلة للتعديل فقط.
    private suspend fun updateTransaction(customerId: String, call: MethodCall): Map<String, Any> {
        val id = requireNotNull(call.argument<String>("transactionId"))
        val original = transactions.getCustomerTransactions(customerId).first { it.id == id }
        val amount = requireNotNull(call.argument<String>("amount"))
        val date = requireNotNull(call.argument<Number>("createdAt"))
        val updated = original.copy(
            type = TransactionType.valueOf(requireNotNull(call.argument<String>("type")).uppercase()),
            amount = ShekelConverter.toAgorot(amount),
            product = call.argument<String>("description")?.trim()?.takeIf { it.isNotEmpty() },
            createdAt = date.toLong()
        )
        transactions.updateTransaction(updated)
        return loadData()
    }

    // نجمع العملاء النشطين والمؤرشفين مع أرصدتهم ونرسل أحدث معاملتين للرئيسية.
    private suspend fun loadData(restoring: Boolean = false): Map<String, Any> {
        val active = GetActiveCustomersUseCase(customers).invoke()
        val archived = GetArchivedCustomersUseCase(customers).invoke()
        val history = transactions.getAllTransactions()
        if (restoring) {
            // نتحقق أن العملة شيكل وأن التاريخ يقع ضمن المجال الذي يدعمه DateTime في Dart.
            val dateLimit = 8_640_000_000_000_000L
            require(history.all { it.currency == "ILS" && it.createdAt in -dateLimit..dateLimit })
        }

        val customerList = (active + archived).map { customer ->
            customer.toMap(calculateBalance(customer.id))
        }
        return mapOf(
            "customers" to customerList,
            "recent" to history.take(2).map { it.toMap() }
        )
    }

    // نختار طريقة الحفظ حسب النوع ونعيد الحركة الجديدة ورصيد العميل بعد تسجيلها.
    private suspend fun addTransaction(id: String, call: MethodCall): Map<String, Any?> {
        val type = call.argument<String>("type")
        val amount = requireNotNull(call.argument<String>("amount"))
        val description = call.argument<String>("description")

        val saved = when (type) {
            "debt" -> AddDebtUseCase(transactions).invoke(id, amount, description)
            "payment" -> AddPaymentUseCase(transactions).invoke(id, amount, description)
            "paid" -> AddPaidTransactionUseCase(transactions).invoke(id, amount, description)
            else -> throw IllegalArgumentException()
        }
        return saved.toMap() + ("balance" to calculateBalance(id))
    }

    // نطابق أسماء الحقول التي يقرأها CustomerModel في Flutter. الرصيد بالأغورات.
    private fun Customer.toMap(balance: Long) = mapOf(
        "id" to id,
        "name" to name,
        "phone" to phone,
        "isArchived" to isArchived,
        "balance" to balance
    )

    // نرسل المعرّف للتعديل والحذف، ونستخدم اسم description لوصف المنتج في Flutter.
    private fun Transaction.toMap() = mapOf(
        "id" to id,
        "customerId" to customerId,
        "type" to type.name.lowercase(),
        "amount" to amount,
        "description" to product,
        "createdAt" to createdAt
    )

    // نوقف استقبال الطلبات ونلغي الأعمال المعلّقة عند فصل محرّك Flutter.
    fun close() {
        channel.setMethodCallHandler(null)
        scope.cancel()
    }
}
