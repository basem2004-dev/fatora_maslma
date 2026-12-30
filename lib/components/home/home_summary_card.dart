import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../common/custom_text.dart';
import 'home_card_surface.dart';

// بطاقة المبيعات أو الديون في الشاشة الرئيسية
class HomeSummaryCard extends StatelessWidget {
  const HomeSummaryCard({
    super.key,
    required this.title,
    required this.amount,
    required this.icon,
    required this.accentColor,
  });

  final String title;
  final String amount;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return HomeCardSurface(
      isSummary: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accentColor, size: 21),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 3),
              child: CustomText(
                text: title,
                textAlign: TextAlign.center,
                weight: FontWeight.w600,
                color: dark
                    ? AppColors.darkTextSecondary
                    : AppColors.settledAmount,
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text.rich(
                TextSpan(
                  text: amount,
                  children: const [
                    TextSpan(text: ' ₪', style: AppTextStyles.sectionTitle),
                  ],
                ),
                textDirection: TextDirection.ltr,
                style: AppTextStyles.summaryAmount.copyWith(
                  fontSize: 26,
                  color: accentColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
