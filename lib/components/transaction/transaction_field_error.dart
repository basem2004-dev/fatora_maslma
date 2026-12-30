import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_text_styles.dart';
import '../common/custom_text.dart';

// رسالة الخطأ تحت الخانة
class TransactionFieldError extends StatelessWidget {
  const TransactionFieldError({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded, size: 22, color: color),
            const Gap(8),
            Expanded(
              child: CustomText(
                text: message,
                style: AppTextStyles.navigationLabel,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
