import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../common/custom_text.dart';

// زر الميكروفون في الشاشة الرئيسية
class HomeVoiceButton extends StatelessWidget {
  const HomeVoiceButton({
    super.key,
    required this.onTap,
    required this.compact,
  });

  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = compact ? 96.0 : 120.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: theme.colorScheme.primaryContainer,
            border: Border.all(color: AppColors.mint.withValues(alpha: 0.6)),
          ),
          child: IconButton.filled(
            tooltip: 'تسجيل معاملة بالصوت',
            onPressed: onTap,
            style: IconButton.styleFrom(
              fixedSize: Size.square(size),
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
            ),
            iconSize: compact ? 52 : 64,
            icon: const Icon(Icons.mic_rounded),
          ),
        ),
        const Gap(8),
        const ExcludeSemantics(
          child: CustomText(
            text: 'تسجيل معاملة بالصوت',
            textAlign: TextAlign.center,
            style: AppTextStyles.button,
          ),
        ),
      ],
    );
  }
}
