import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/transaction_type.dart';
import '../common/custom_text.dart';
import 'transaction_type_button.dart';

// اختيار نوع المعاملة مع شرح النوع المختار
class TransactionTypeSelector extends StatelessWidget {
  const TransactionTypeSelector({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  final TransactionType? selectedType;
  final ValueChanged<TransactionType> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    String description;
    Color color;
    switch (selectedType) {
      case TransactionType.debt:
        description = 'يزيد على العميل دينًا جديدًا';
        color = AppColors.debt;
        break;
      case TransactionType.payment:
        description = 'يخصم المبلغ من دين العميل';
        color = isDark ? AppColors.darkHelperText : AppColors.payment;
        break;
      case TransactionType.paid:
        description = 'يُسجّل في السجل دون تغيير الرصيد';
        color = AppColors.paid;
        break;
      case null:
        description = 'اختر نوع المعاملة';
        color = Theme.of(context).colorScheme.onSurfaceVariant;
        break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CustomText(text: 'نوع المعاملة', style: AppTextStyles.fieldLabel),
        const Gap(14),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final type in TransactionType.values) ...[
                if (type.index > 0) const Gap(28),
                Expanded(
                  child: TransactionTypeButton(
                    type: type,
                    isSelected: type == selectedType,
                    onPressed: () => onChanged(type),
                  ),
                ),
              ],
            ],
          ),
        ),
        const Gap(12),
        CustomText(
          text: description,
          style: AppTextStyles.navigationLabel,
          color: color,
        ),
      ],
    );
  }
}
