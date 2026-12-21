import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class BalanceSummaryCard extends StatelessWidget {
  const BalanceSummaryCard({
    super.key,
    required this.totalDebt,
    required this.activeCustomerCount,
  });

  final String totalDebt;
  final int activeCustomerCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final labelStyle = AppTextStyles.body.copyWith(
      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextPrimary,
    );

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: isDark ? Border.all(color: colors.outline) : null,
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.black.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 24, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('إجمالي الديون المستحقة', style: labelStyle),
                const SizedBox(height: 6),
                // نحافظ على ترتيب المبلغ ورمز الشيكل داخل الواجهة العربية.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text.rich(
                    TextSpan(
                      text: totalDebt,
                      children: const [
                        TextSpan(text: ' ₪', style: AppTextStyles.sectionTitle),
                      ],
                    ),
                    textDirection: TextDirection.ltr,
                    style: AppTextStyles.summaryAmount.copyWith(
                      color: isDark
                          ? AppColors.darkHelperText
                          : AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            thickness: 1,
            color: colors.outline.withValues(alpha: 0.33),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 24, 14),
            child: Row(
              children: [
                Expanded(child: Text('العملاء النشطون', style: labelStyle)),
                const SizedBox(width: 12),
                Text(
                  '$activeCustomerCount',
                  style: AppTextStyles.balance.copyWith(
                    color: isDark
                        ? AppColors.white
                        : AppColors.lightHomeHeading,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
