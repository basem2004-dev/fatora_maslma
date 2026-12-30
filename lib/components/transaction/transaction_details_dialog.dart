import 'package:flutter/material.dart';

import '../../models/transaction_model.dart';
import '../common/custom_button.dart';
import 'transaction_summary_dialog.dart';

// نافذة تفاصيل المعاملة
class TransactionDetailsDialog extends StatelessWidget {
  const TransactionDetailsDialog({
    super.key,
    required this.customerName,
    required this.transaction,
  });

  final String customerName;
  final TransactionModel transaction;

  @override
  Widget build(BuildContext context) {
    return TransactionSummaryDialog(
      title: 'تفاصيل المعاملة',
      customerName: customerName,
      type: transaction.type,
      amount: transaction.amount,
      // الرصيد وقت المعاملة وليس الرصيد الحالي
      balanceAfter: transaction.balanceAfter,
      createdAt: transaction.createdAt,
      description: transaction.description.isEmpty
          ? 'لا يوجد وصف'
          : transaction.description,
      actions: [
        CustomButton(text: 'إغلاق', onTap: () => Navigator.pop(context)),
      ],
    );
  }
}
