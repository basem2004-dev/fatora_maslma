import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/recent_transaction.dart';
import '../../models/transaction_type.dart';

class RecentTransactionRow extends StatelessWidget {
  const RecentTransactionRow({super.key, required this.transaction});

  final RecentTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    String label;
    Color color;
    switch (transaction.type) {
      case TransactionType.debt:
        label = 'دين';
        color = AppColors.debtAmount;
        break;
      case TransactionType.payment:
        label = 'دفعة';
        color = AppColors.payment;
        break;
      case TransactionType.paid:
        label = 'مدفوع';
        color = AppColors.paid;
        break;
    }

    return Row(
      children: [
        Expanded(
          flex: 5,
          child: Row(
            children: [
              CircleAvatar(radius: 4, backgroundColor: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  transaction.customerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(color: color),
          ),
        ),
        // يبقى المبلغ على اليسار ورمز الشيكل بعد الرقم في الواجهة العربية.
        Expanded(
          flex: 4,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerEnd,
            child: Text.rich(
              TextSpan(
                text: transaction.amount,
                children: const [
                  TextSpan(text: ' ₪', style: AppTextStyles.caption),
                ],
              ),
              textDirection: TextDirection.ltr,
              style: AppTextStyles.sectionTitle.copyWith(
                color: isDark ? AppColors.darkHelperText : AppColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
