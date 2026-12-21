import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

import '../../core/theme/app_text_styles.dart';
import '../../models/transaction_type.dart';

class TransactionDescriptionField extends StatelessWidget {
  const TransactionDescriptionField({
    super.key,
    required this.controller,
    required this.type,
  });

  final TextEditingController controller;
  final TransactionType type;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('الوصف (اختياري)', style: AppTextStyles.fieldLabel),
        const SizedBox(height: 10),
        Semantics(
          label: 'الوصف (اختياري)',
          child: TextField(
            controller: controller,
            textInputAction: TextInputAction.done,
            style: AppTextStyles.body,
            decoration: InputDecoration(
              hintText: type == TransactionType.payment
                  ? 'ملاحظة على الدفعة'
                  : 'مثال: سكر وأرز وزيت',
              constraints: const BoxConstraints(
                minHeight: AppSpacing.controlHeight,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
