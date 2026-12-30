import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/transaction_type.dart';
import '../common/custom_text_field.dart';
import '../common/custom_text.dart';

// خانة وصف المعاملة
class TransactionDescriptionField extends StatelessWidget {
  const TransactionDescriptionField({
    super.key,
    required this.controller,
    required this.type,
  });

  final TextEditingController controller;
  final TransactionType? type;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CustomText(
          text: 'الوصف (اختياري)',
          style: AppTextStyles.fieldLabel,
        ),
        const Gap(10),
        Semantics(
          label: 'الوصف (اختياري)',
          child: CustomTextField(
            controller: controller,
            minLines: 1,
            maxLines: 3,
            minHeight: AppSpacing.controlHeight,
            textInputAction: TextInputAction.done,
            style: AppTextStyles.body,
            hint: type == TransactionType.payment
                ? 'ملاحظة على الدفعة'
                : 'اكتب وصف المعاملة',
          ),
        ),
      ],
    );
  }
}
