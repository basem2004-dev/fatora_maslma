import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/transaction_type.dart';
import 'transaction_type_button.dart';

class TransactionTypeSelector extends StatelessWidget {
  const TransactionTypeSelector({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  final TransactionType selectedType;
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
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('نوع المعاملة', style: AppTextStyles.fieldLabel),
        const SizedBox(height: 14),
        // نعرض زرًا لكل نوع، ويظل ارتفاع الأزرار متساويًا عند التفاف النص.
        IntrinsicHeight(
          child: Row(
            spacing: 28,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final type in TransactionType.values)
                Expanded(
                  child: TransactionTypeButton(
                    type: type,
                    isSelected: type == selectedType,
                    onPressed: () => onChanged(type),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          description,
          style: AppTextStyles.navigationLabel.copyWith(color: color),
        ),
      ],
    );
  }
}
