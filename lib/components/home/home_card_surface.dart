import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

// خلفية بطاقات الشاشة الرئيسية
class HomeCardSurface extends StatelessWidget {
  const HomeCardSurface({
    super.key,
    required this.child,
    this.isSummary = false,
  });

  final Widget child;
  final bool isSummary;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final radius = BorderRadius.circular(isSummary ? 24 : 16);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: radius,
        border: dark ? Border.all(color: colors.outline) : null,
        boxShadow: dark
            ? null
            : [
                BoxShadow(
                  color: AppColors.black.withValues(alpha: 0.08),
                  blurRadius: isSummary ? 14 : 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}
