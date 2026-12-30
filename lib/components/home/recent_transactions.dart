import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/recent_transaction.dart';
import '../common/custom_text.dart';
import 'home_card_surface.dart';
import 'recent_transaction_row.dart';

// عرض آخر 3 معاملات في الشاشة الرئيسية
class RecentTransactions extends StatelessWidget {
  const RecentTransactions({
    super.key,
    required this.transactions,
    this.onRetry,
  });

  final List<RecentTransaction> transactions;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return HomeCardSurface(
      isSummary: true,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: CustomText(
                    text: 'آخر 3 معاملات',
                    style: AppTextStyles.sectionTitle,
                  ),
                ),
                Icon(Icons.history_rounded, color: colors.onPrimaryContainer),
              ],
            ),
            const Gap(14),
            // رسالة تعذّر التحميل وزر إعادة المحاولة
            if (onRetry != null) ...[
              const CustomText(
                text: 'تعذّر تحميل المعاملات',
                textAlign: TextAlign.center,
              ),
              TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const CustomText(text: 'إعادة المحاولة'),
                style: TextButton.styleFrom(
                  foregroundColor: colors.onPrimaryContainer,
                ),
              ),
            ] else if (transactions.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: CustomText(
                  text: 'لا توجد معاملات بعد',
                  textAlign: TextAlign.center,
                  color: colors.brightness == Brightness.dark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightOutline,
                ),
              )
            else
              for (var index = 0; index < transactions.length; index++) ...[
                if (index > 0) const Divider(height: 20),
                RecentTransactionRow(transaction: transactions[index]),
              ],
          ],
        ),
      ),
    );
  }
}
