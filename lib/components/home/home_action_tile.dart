import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class HomeActionTile extends StatelessWidget {
  const HomeActionTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.isPrimary = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onTap;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final foreground = isPrimary ? colors.onPrimary : colors.onSurface;
    final archiveBackground = isDark ? colors.surface : Colors.transparent;

    return Semantics(
      button: true,
      enabled: onTap != null,
      child: Material(
        color: isPrimary ? colors.primary : archiveBackground,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: isPrimary
                      ? colors.onPrimary
                      : AppColors.mint,
                  child: Icon(
                    icon,
                    color: isPrimary ? AppColors.black : colors.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.sectionTitle.copyWith(
                          color: foreground,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: AppTextStyles.navigationLabel.copyWith(
                          color: foreground,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isPrimary)
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 17,
                    color: foreground,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
