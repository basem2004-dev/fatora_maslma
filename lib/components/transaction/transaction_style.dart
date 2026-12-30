import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/transaction_type.dart';

// اسم نوع المعاملة وإشارته ولونه
class TransactionStyle {
  static String label(TransactionType type, {bool short = false}) {
    switch (type) {
      case TransactionType.debt:
        return 'دين';
      case TransactionType.payment:
        return 'دفعة';
      case TransactionType.paid:
        return short ? 'مدفوع' : 'شراء مدفوع';
    }
  }

  static String sign(TransactionType type) {
    if (type == TransactionType.debt) return '+';
    if (type == TransactionType.payment) return '-';
    return '';
  }

  static Color reviewColor(TransactionType type, ColorScheme colors) {
    switch (type) {
      case TransactionType.debt:
        return AppColors.debt;
      case TransactionType.payment:
        return colors.onPrimaryContainer;
      case TransactionType.paid:
        return colors.brightness == Brightness.dark
            ? AppColors.paidContainer
            : AppColors.paid;
    }
  }

  // إذا كان للعميل رصيد نكتب «له» بدل إشارة السالب
  static String balance(String? amount) {
    if (amount == null) return '—';
    if (amount.startsWith('-')) return '${amount.substring(1)} ₪ له';
    return '$amount ₪';
  }
}
