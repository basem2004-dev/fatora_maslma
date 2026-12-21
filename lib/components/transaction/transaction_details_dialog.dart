import 'package:flutter/material.dart';

import '../../models/transaction_model.dart';
import 'transaction_summary_dialog.dart';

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
      // نعرض الرصيد وقت تسجيل المعاملة حتى لو تغيّر رصيد العميل بعدها.
      balanceAfter: transaction.balanceAfter,
      createdAt: transaction.createdAt,
      description: transaction.description.isEmpty
          ? 'لا يوجد وصف'
          : transaction.description,
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إغلاق'),
        ),
      ],
    );
  }
}
