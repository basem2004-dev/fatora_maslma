import 'package:flutter/material.dart';

import '../../core/theme/app_text_styles.dart';

class TransactionCommandInput extends StatelessWidget {
  const TransactionCommandInput({
    super.key,
    required this.controller,

    required this.onReview,
    required this.onRetry,
  });

  final TextEditingController controller;
  final VoidCallback onReview;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'يمكنك تعديل النص للعرض. بيانات المثال ثابتة ولا يتم تحليل النص.',
          textAlign: TextAlign.center,
          style: AppTextStyles.body,
        ),
        const SizedBox(height: 18),
        TextField(
          controller: controller,
          minLines: 1,
          maxLines: 3,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => onReview(),
          decoration: const InputDecoration(
            labelText: 'نص المعاملة',
            hintText: 'أبو محمد دين 120 شيكل',
          ),
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: onReview,
          child: const Text('عرض مثال للمراجعة'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.mic_none_rounded),
          label: const Text('إعادة المعاينة'),
        ),
      ],
    );
  }
}
