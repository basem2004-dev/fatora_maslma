import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/shekel.dart';
import '../../models/transaction_type.dart';
import '../common/custom_text.dart';
import 'transaction_style.dart';

// عرض الرصيد بعد العملية قبل حفظها
class TransactionBalancePreview extends StatelessWidget {
  const TransactionBalancePreview({
    super.key,
    required this.type,
    required this.amountController,
    required this.balanceAgorot,
  });

  final TransactionType type;
  final TextEditingController amountController;
  final int balanceAgorot;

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
        final balance = Shekel.preview(balanceAgorot, type, value.text);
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
                child: CustomText(
                  text: 'الرصيد بعد العملية',
                  weight: FontWeight.w600,
                  color: colors.onPrimaryContainer,
                ),
              ),
              const Gap(8),
              Expanded(
                flex: 2,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: CustomText(
                    text: TransactionStyle.balance(balance),
                    textDirection: TextDirection.ltr,
                    style: AppTextStyles.balance,
                    color: amountColor,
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
