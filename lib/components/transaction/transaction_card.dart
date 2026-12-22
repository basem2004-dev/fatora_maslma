import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/transaction_model.dart';
import '../../models/transaction_type.dart';
import 'transaction_style.dart';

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
    String sign;
    Color color;
    switch (transaction.type) {
      case TransactionType.debt:
        sign = '+';
        color = AppColors.debt;
        break;
      case TransactionType.payment:
        sign = '-';
        color = isDark ? AppColors.darkHelperText : AppColors.payment;
        break;
      case TransactionType.paid:
        sign = '';
        color = isDark ? AppColors.paidContainer : AppColors.paid;
        break;
    }
    final amount = transaction.amount;
    final style = AppTextStyles.transactionType.copyWith(color: color);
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
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: style),
                    Text(
                      transaction.description.isEmpty
                          ? '–'
                          : transaction.description,
                      style: caption,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                flex: 2,
                child: Column(
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$sign$amount ₪',
                        textDirection: TextDirection.ltr,
                        style: style,
                      ),
                    ),
                    Text(
                      DateFormatter.dayMonthYear(transaction.createdAt),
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
