import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../components/common/custom_button.dart';
import '../../components/home/home_summary_card.dart';
import '../../components/home/home_voice_button.dart';
import '../../components/home/recent_transactions.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/recent_transaction.dart';

// الشاشة الرئيسية
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.totalDebt,
    required this.todaySales,
    required this.recentTransactions,
    required this.onVoiceTap,
    required this.onManualTap,
    required this.onRetry,
  });

  final String totalDebt;
  final String? todaySales;
  final List<RecentTransaction> recentTransactions;
  final VoidCallback onVoiceTap;
  final VoidCallback onManualTap;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final buttonColor = Theme.of(context).colorScheme.onPrimaryContainer;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 600;
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: constraints.maxWidth < 360 ? 16 : 20,
                vertical: compact ? 12 : 20,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // بطاقتا المبيعات والديون
                  _buildSummary(context),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: compact ? 14 : 22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // زر تسجيل معاملة بالصوت
                        HomeVoiceButton(onTap: onVoiceTap, compact: compact),
                        Gap(compact ? 8 : 12),
                        // زر تسجيل معاملة يدويًا
                        CustomButton(
                          text: 'تسجيل معاملة يدويًا',
                          onTap: onManualTap,
                          outlined: true,
                          textColor: buttonColor,
                          side: BorderSide(color: buttonColor),
                          height: 48,
                          textStyle: AppTextStyles.sectionTitle,
                          icon: Icons.edit_outlined,
                          iconSize: 20,
                        ),
                      ],
                    ),
                  ),
                  // عرض آخر 3 معاملات
                  RecentTransactions(
                    transactions: recentTransactions,
                    onRetry: todaySales == null ? onRetry : null,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSummary(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // بطاقة إجمالي مبيعات اليوم
          Expanded(
            child: HomeSummaryCard(
              title: 'إجمالي مبيعات اليوم',
              amount: todaySales ?? '—',
              icon: Icons.point_of_sale_outlined,
              accentColor: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ),
          const Gap(12),
          // بطاقة إجمالي الديون
          Expanded(
            child: HomeSummaryCard(
              title: 'إجمالي الديون',
              amount: totalDebt,
              icon: Icons.receipt_long_outlined,
              accentColor: AppColors.debt,
            ),
          ),
        ],
      ),
    );
  }
}
