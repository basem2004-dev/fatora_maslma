import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/recent_transaction.dart';
import '../../models/transaction_type.dart';
import '../transaction/transaction_style.dart';

class RecentTransactionRow extends StatelessWidget {
  const RecentTransactionRow({super.key, required this.transaction});

  final RecentTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final label = TransactionStyle.label(transaction.type, short: true);
    var color = AppColors.debtAmount;
    if (transaction.type == TransactionType.payment) {
      color = AppColors.payment;
    } else if (transaction.type == TransactionType.paid) {
      color = AppColors.paid;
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
