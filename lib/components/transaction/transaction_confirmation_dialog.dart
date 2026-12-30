import 'package:flutter/material.dart';

import '../../models/transaction_type.dart';
import '../common/custom_button.dart';
import 'transaction_summary_dialog.dart';

// نافذة تأكيد المعاملة قبل الحفظ
class TransactionConfirmationDialog extends StatelessWidget {
  const TransactionConfirmationDialog({
    super.key,
    required this.customerName,
    required this.type,
    required this.amount,
    required this.description,
    required this.balanceAfter,
  });

  final String customerName;
  final TransactionType type;
  final String amount;
  final String description;
  final String? balanceAfter;

  @override
  Widget build(BuildContext context) {
    return TransactionSummaryDialog(
      title: 'تأكيد المعاملة',
      subtitle: 'راجع البيانات قبل حفظ المعاملة',
      balanceAfter: balanceAfter,
      customerName: customerName,
      type: type,
      amount: amount,
      description: description,
      actions: [
        // زر تأكيد الحفظ
        CustomButton(
          text: 'تأكيد الحفظ',
          onTap: () => Navigator.pop(context, true),
        ),
        // زر الرجوع للتعديل
        CustomButton(
          text: 'رجوع للتعديل',
          outlined: true,
          onTap: () => Navigator.pop(context, false),
        ),
      ],
    );
  }
}
