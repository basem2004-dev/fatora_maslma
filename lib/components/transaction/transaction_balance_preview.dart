import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/transaction_type.dart';
import 'transaction_style.dart';

class TransactionBalancePreview extends StatelessWidget {
  const TransactionBalancePreview({
    super.key,
    required this.type,
    required this.amountController,
  });

  final TransactionType type;
  final TextEditingController amountController;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final amountColor = type == TransactionType.debt
        ? AppColors.debtAmount
        : TransactionStyle.reviewColor(type, colors);

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: amountController,
      builder: (context, value, _) {
        if (value.text.isEmpty) return const SizedBox.shrink();
        return Container(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.controlHeight,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  'الرصيد بعد العملية',
                  style: AppTextStyles.fieldLabel.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    '—',
                    textDirection: TextDirection.ltr,
                    style: AppTextStyles.balance.copyWith(color: amountColor),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
