import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class SplashLogo extends StatelessWidget {
  const SplashLogo({super.key, required this.isDark, required this.size});

  final bool isDark;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDark ? AppColors.primary : AppColors.white,
      ),
      alignment: Alignment.center,
      child: Image.asset(
        isDark
            ? 'assets/images/fatora_logo_dark.png'
            : 'assets/images/fatora_logo_light.png',
        width: size * (isDark ? 168 : 160) / 214,
        semanticLabel: isDark ? null : 'فاتورة',
        excludeFromSemantics: isDark,
      ),
    );
  }
}
