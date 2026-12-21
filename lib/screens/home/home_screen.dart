import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

import 'package:flutter/services.dart';

import '../../components/home/balance_summary_card.dart';
import '../../components/home/quick_actions.dart';
import '../../components/home/recent_transactions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/recent_transaction.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onCustomersTap,
    required this.onArchiveTap,
    required this.onAddCustomerTap,
    required this.onRecordTransactionTap,
    required this.activeCustomerCount,
    required this.totalDebt,
    required this.recentTransactions,
  });

  final VoidCallback onCustomersTap;
  final VoidCallback onArchiveTap;
  final VoidCallback onAddCustomerTap;
  final VoidCallback onRecordTransactionTap;
  final int activeCustomerCount;
  final String totalDebt;
  final List<RecentTransaction> recentTransactions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final headerColor = isDark ? theme.colorScheme.surface : AppColors.primary;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          ColoredBox(
            color: headerColor,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(32, 16, 32, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'معاينة ببيانات تجريبية',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                    Text(
                      'فاتورة',
                      style: AppTextStyles.splashTitle.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // تمتد الترويسة خلف أعلى البطاقة فقط مهما تغيّر ارتفاع النص.
          Stack(
            children: [
              Container(height: 32, color: headerColor),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageHorizontal,
                ),
                child: BalanceSummaryCard(
                  totalDebt: totalDebt,
                  activeCustomerCount: activeCustomerCount,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageHorizontal,
              vertical: 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'ماذا تريد أن تفعل؟',
                  style: AppTextStyles.sectionTitle,
                ),
                const SizedBox(height: 22),
                QuickActions(
                  onRecordTransactionTap: onRecordTransactionTap,
                  onAddCustomerTap: onAddCustomerTap,
                  onCustomersTap: onCustomersTap,
                  onArchiveTap: onArchiveTap,
                ),
                const SizedBox(height: 16),
                RecentTransactions(transactions: recentTransactions),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
