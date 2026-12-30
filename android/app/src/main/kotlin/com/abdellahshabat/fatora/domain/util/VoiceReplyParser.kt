package com.abdellahshabat.fatora.domain.util

import com.abdellahshabat.fatora.data.database.entity.TransactionType
import org.json.JSONObject

// Transaction details found in the spoken text.
// Unclear details stay null so the user can complete them.
// بيانات المعاملة من كلام المستخدم، وما لم يتضح يبقى null ليكمله بنفسه.
data class VoiceTransaction(

    val type: TransactionType?,

    // Amount in agorot | المبلغ بالأغورات
    val amount: Long?,

    val customerName: String?,

    val product: String?
)

// Converts the Gemini reply into transaction details.
// تحويل رد Gemini إلى بيانات معاملة.

object VoiceReplyParser {

    fun parse(reply: String): VoiceTransaction {
        val item = JSONObject(reply)

        return VoiceTransaction(
            type = parseType(readText(item, "type")),
            amount = parseAmount(readText(item, "amount")),
            customerName = readText(item, "customerName"),
            product = readText(item, "product")
        )
    }

    // Empty text is treated as missing | النص الفارغ يعتبر غير موجود
    private fun readText(item: JSONObject, key: String): String? {
        if (item.isNull(key)) return null

        return item.getString(key).trim().takeIf { it.isNotEmpty() }
    }

    private fun parseType(value: String?): TransactionType? {
        return TransactionType.entries.find { it.name.lowercase() == value }
    }

    // Invalid amounts are left empty instead of being guessed
    // المبلغ غير الصالح يبقى فارغاً ولا يتم تخمينه
    private fun parseAmount(value: String?): Long? {
        if (value == null) return null

        return try {
            ShekelConverter.toAgorot(value)
        } catch (e: IllegalArgumentException) {
            null
        } catch (e: ArithmeticException) {
            null
        }
    }
}
