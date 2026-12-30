import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/transaction_model.dart';
import '../../models/transaction_type.dart';
import '../common/custom_text.dart';
import 'transaction_style.dart';

// بطاقة المعاملة في سجل العميل
class TransactionCard extends StatelessWidget {
  const TransactionCard({
    super.key,
    required this.transaction,
    required this.onTap,
  });

  final TransactionModel transaction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final label = TransactionStyle.label(transaction.type, short: true);
    final sign = TransactionStyle.sign(transaction.type);
    var color = TransactionStyle.reviewColor(
      transaction.type,
      theme.colorScheme,
    );
    if (transaction.type == TransactionType.payment) {
      color = isDark ? AppColors.darkHelperText : AppColors.payment;
    }
    final amount = transaction.amount;
    final caption = theme.textTheme.bodySmall;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Row(
            children: [
              Container(width: 3, height: 28, color: color),
              const Gap(12),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: label,
                      style: AppTextStyles.transactionType,
                      color: color,
                    ),
                    CustomText(
                      text: transaction.description.isEmpty
                          ? '–'
                          : transaction.description,
                      style: caption,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Gap(12),
              Flexible(
                flex: 2,
                child: Column(
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: CustomText(
                        text: '$sign$amount ₪',
                        textDirection: TextDirection.ltr,
                        style: AppTextStyles.transactionType,
                        color: color,
                      ),
                    ),
                    CustomText(
                      text: DateFormatter.dayMonthYear(transaction.createdAt),
                      textDirection: TextDirection.ltr,
                      style: caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
