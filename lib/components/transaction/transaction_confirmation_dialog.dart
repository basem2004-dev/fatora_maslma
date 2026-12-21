import 'package:flutter/material.dart';

import '../../models/transaction_type.dart';
import 'transaction_summary_dialog.dart';

class TransactionConfirmationDialog extends StatelessWidget {
  const TransactionConfirmationDialog({
    super.key,
    required this.customerName,
    required this.type,
    required this.amount,
    required this.description,
  });

  final String customerName;
  final TransactionType type;
  final String amount;
  final String description;

  @override
  Widget build(BuildContext context) {
    return TransactionSummaryDialog(
      title: 'تأكيد المعاملة',
      subtitle: 'معاينة فقط، لن تُحفظ المعاملة',
      customerName: customerName,
      type: type,
      amount: amount,
      description: description,
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('تأكيد المعاينة'),
        ),
        OutlinedButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('رجوع للتعديل'),
        ),
      ],
    );
  }
}
