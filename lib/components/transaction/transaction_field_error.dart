import 'package:flutter/material.dart';

import '../../core/theme/app_text_styles.dart';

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
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: AppTextStyles.navigationLabel.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
