import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_text_styles.dart';
import 'custom_button.dart';
import 'custom_text.dart';

// نافذة تأكيد مشتركة
class ConfirmationDialog extends StatelessWidget {
  const ConfirmationDialog({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel = 'إلغاء',
    this.onSecondary,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String message;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      insetPadding: const EdgeInsets.all(24),
      constraints: const BoxConstraints.tightFor(width: 315),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          children: [
            CircleAvatar(
              radius: 41.5,
              backgroundColor: iconBackground,
              child: Icon(icon, size: 38, color: iconColor),
            ),
            const Gap(18),
            CustomText(
              text: title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const Gap(22),
            CustomText(
              text: message,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const Gap(36),
            // زر التأكيد
            CustomButton(width: 193, text: primaryLabel, onTap: onPrimary),
            // الزر الثاني، وهو الإلغاء غالبًا
            if (secondaryLabel != null) ...[
              const Gap(12),
              CustomButton(
                width: 193,
                text: secondaryLabel!,
                outlined: true,
                onTap: onSecondary ?? () => Navigator.pop(context),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
