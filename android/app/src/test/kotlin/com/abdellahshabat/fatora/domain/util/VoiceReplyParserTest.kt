package com.abdellahshabat.fatora.domain.util

import com.abdellahshabat.fatora.data.database.entity.TransactionType
import org.json.JSONException
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertThrows
import org.junit.Test

class VoiceReplyParserTest {

    // Complete reply | رد كامل
    @Test
    fun readsAllDetails() {
        val parsed = VoiceReplyParser.parse(
            """{"type":"payment","amount":"20.50","customerName":" أبو أحمد ","product":"سكر"}"""
        )

        assertEquals(TransactionType.PAYMENT, parsed.type)
        assertEquals(2050L, parsed.amount)
        assertEquals("أبو أحمد", parsed.customerName)
        assertEquals("سكر", parsed.product)
    }

    // Unclear details stay empty | ما لم يتضح يبقى فارغاً
    @Test
    fun keepsUnclearDetailsEmpty() {
        val replies = listOf(
            "{}",
            """{"type":null,"amount":null,"customerName":null,"product":null}""",
            """{"type":"other","amount":"","customerName":" ","product":""}"""
        )

        replies.forEach { reply ->
            assertEquals(VoiceTransaction(null, null, null, null), VoiceReplyParser.parse(reply))
        }
    }

    // Invalid amounts are never guessed | المبلغ غير الصالح لا يتم تخمينه
    @Test
    fun acceptsValidAmountsOnly() {
        val amounts = mapOf("35" to 3500L, "35.00" to 3500L, "0.50" to 50L, "٣٥" to 3500L)
        val invalid = listOf("0", "-5", "35 شيكل", "1.234", "12,50", "99999999999999999999")

        amounts.forEach { (text, expected) -> assertEquals(expected, parseAmount(text)) }
        invalid.forEach { text -> assertNull(text, parseAmount(text)) }
    }

    // Unreadable reply | رد غير مفهوم
    @Test
    fun rejectsUnreadableReply() {
        listOf("", "كلام", "[]").forEach { reply ->
            assertThrows(JSONException::class.java) { VoiceReplyParser.parse(reply) }
        }
    }

    private fun parseAmount(text: String): Long? {
        return VoiceReplyParser.parse(JSONObject().put("amount", text).toString()).amount
    }
}
