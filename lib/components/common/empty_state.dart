import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_colors.dart';
import 'custom_text.dart';

// رسالة تظهر عندما تكون القائمة فارغة
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    this.action,
    this.radius = 64,
  });

  final IconData icon;
  final String title;
  final String? description;
  final Widget? action;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Align(
      alignment: const Alignment(0, -0.25),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: radius,
              backgroundColor: isDark
                  ? theme.colorScheme.primaryContainer
                  : AppColors.mint,
              child: Icon(
                icon,
                size: radius * 0.95,
                color: isDark ? AppColors.mint : AppColors.primary,
              ),
            ),
            const Gap(24),
            CustomText(
              text: title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            if (description != null) ...[
              const Gap(8),
              CustomText(
                text: description!,
                textAlign: TextAlign.center,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightOutline,
              ),
            ],
            if (action != null) ...[const Gap(32), action!],
          ],
        ),
      ),
    );
  }
}
