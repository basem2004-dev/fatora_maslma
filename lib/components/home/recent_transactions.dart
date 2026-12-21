import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/recent_transaction.dart';
import 'recent_transaction_row.dart';

class RecentTransactions extends StatelessWidget {
  const RecentTransactions({super.key, required this.transactions});

  // تصل المعاملات مرتبة من الأحدث إلى الأقدم.
  final List<RecentTransaction> transactions;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('آخر المعاملات', style: AppTextStyles.sectionTitle),
        const SizedBox(height: 16),
        if (transactions.isEmpty)
          Text(
            'لا توجد معاملات بعد',
            style: AppTextStyles.body.copyWith(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightOutline,
            ),
          )
        else
          Column(
            spacing: 10,
            children: [
              for (final transaction in transactions.take(2))
                RecentTransactionRow(transaction: transaction),
            ],
          ),
      ],
    );
  }
}
