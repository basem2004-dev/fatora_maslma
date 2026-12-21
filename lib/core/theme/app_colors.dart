import 'package:flutter/material.dart';

/// ألوان واجهات فاتورة في الوضعين الفاتح والداكن.
abstract final class AppColors {
  // الهوية والأزرار
  static const Color primary = Color(0xFF0D7A5F);
  static const Color mint = Color(0xFF9ADACA);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color onPrimary = white;
  static const Color success = primary;
  static const Color error = Color(0xFFE53935);

  // المعاملات: يختلف لون المبلغ عن لون العنوان في سجل المعاملات.
  static const Color debt = error;
  static const Color debtAmount = Color(0xFFFF0000);
  static const Color debtContainer = Color(0xFFD89494);
  static const Color payment = primary;
  static const Color paymentContainer = Color(0xFFE3F3EE);
  static const Color paid = Color(0xFF4F46E5);
  static const Color paidAmount = Color(0xFF4E45E1);
  static const Color paidContainer = Color(0xFFA8A6D8);

  // أرصدة العملاء
  static const Color credit = payment;
  static const Color settledAmount = Color(0xFF606D69);
  static const Color lightSettledBalance = lightTextPrimary;
  static const Color darkSettledBalance = Color(0xFFA3BFB6);

  // تنبيه الأرشيف
  static const Color archiveText = Color(0xFF4338CA);
  static const Color archiveIcon = Color(0xFF645DE1);
  static const Color lightArchiveBackground = Color(0xFFBCC7E9);
  static const Color darkArchiveBackground = Color(0xFF1E2446);

  // التسجيل الصوتي ومراجعة المعاملة
  static const Color voiceWave = Color(0xFF006A51);
  static const Color voiceWaveMuted = Color(0xFFDAF3E8);
  static const Color lightVoiceContainer = Color(0xFFE6F4F0);
  static const Color darkVoiceContainer = darkPrimaryContainer;
  static const Color stopRecording = error;

  // الوضع الفاتح
  static const Color lightBackground = Color(0xFFF4F6F5);
  static const Color lightSurface = white;
  static const Color lightSurfaceMuted = Color(0xFFE3E8E6);
  static const Color lightPrimaryContainer = paymentContainer;
  static const Color lightTextPrimary = Color(0xFF494F4D);
  static const Color lightTextSecondary = Color(0xFFAEB1B0);
  static const Color lightOutline = Color(0xFF707070);
  static const Color lightInputBorder = Color(0xFFE1E3E2);
  static const Color lightConfirmationLabel = Color(0xFF444A48);
  static const Color lightScrim = Color(0x66000000);

  // الوضع الداكن
  static const Color darkBackground = Color(0xFF0B1210);
  static const Color darkSurface = Color(0xFF141F1C);
  static const Color darkSurfaceMuted = darkSurface;
  static const Color darkPrimaryContainer = Color(0xFF15362D);
  static const Color darkTextPrimary = white;
  static const Color darkTextSecondary = lightTextSecondary;
  static const Color darkHelperText = Color(0xFF26A682);
  static const Color darkOutline = lightOutline;
  static const Color darkInputBorder = Color(0xFF2B3230);
  static const Color darkScrim = Color(0xE0000000);

  // الرئيسية وشريط التنقل
  static const Color lightHomeHeading = Color(0xFF1E2623);
  static const Color homeCustomerIcon = Color(0xFF168066);
  static const Color darkHomeNavIcon = Color(0xFFC9CCCB);
  static const Color darkArchiveNavIcon = Color(0xFFFAFAFA);

  // البحث ونافذة اختيار العميل
  static const Color lightSearchHint = Color(0xAB141F1C);
  static const Color customerPickerHandle = Color(0xFFBFC1C1);
  static const Color darkPickerSettledAmount = Color(0xFFA9C2B9);
  static const Color darkPickerSettledLabel = Color(0xFFAFC6BE);
  static const Color darkSheetScrim = Color(0xE00B1210);
}
