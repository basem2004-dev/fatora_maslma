import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/transaction_type.dart';
import '../../models/voice_transaction.dart';

class VoiceTransactionReview extends StatelessWidget {
  const VoiceTransactionReview({
    super.key,
    required this.draft,
    required this.transcript,
    required this.description,
    required this.onConfirm,
    required this.onRetry,
    required this.onEdit,
  });

  final VoiceTransaction draft;
  final String transcript;
  final String description;
  final VoidCallback onConfirm;
  final VoidCallback onRetry;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final muted = dark ? colors.onSurfaceVariant : AppColors.settledAmount;
    String label;
    Color accent;
    switch (draft.type) {
      case TransactionType.debt:
        label = 'دين';
        accent = AppColors.debt;
        break;
      case TransactionType.payment:
        label = 'دفعة';
        accent = colors.onPrimaryContainer;
        break;
      case TransactionType.paid:
        label = 'شراء مدفوع';
        accent = dark ? AppColors.paidContainer : AppColors.paid;
        break;
    }
    final decoration = BoxDecoration(
      color: colors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: colors.outline, width: 0.5),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: CircleAvatar(
            radius: 62,
            backgroundColor: dark
                ? AppColors.darkVoiceContainer
                : AppColors.primary,
            child: const Icon(
              Icons.check_rounded,
              size: 60,
              color: AppColors.white,
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'مثال لمراجعة المعاملة',
          textAlign: TextAlign.center,
          style: AppTextStyles.screenTitle,
        ),
        const SizedBox(height: 6),
        Text(
          'بيانات تجريبية ثابتة، لن تُحفظ المعاملة',
          textAlign: TextAlign.center,
          style: AppTextStyles.body.copyWith(color: muted),
        ),
        const SizedBox(height: 18),
        Container(
          decoration: decoration,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'النص التجريبي',
                style: AppTextStyles.navigationLabel.copyWith(color: muted),
              ),
              Text(transcript, style: AppTextStyles.sectionTitle),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Container(
          decoration: decoration,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              _Detail(label: 'العميل', value: draft.customer.name),
              _Detail(label: 'نوع المعاملة', value: label, color: accent),
              _Detail(label: 'المبلغ', value: draft.amount, money: true),
              const _Detail(label: 'الرصيد بعد العملية', value: '—'),
              if (description.isNotEmpty)
                _Detail(label: 'الوصف', value: description),
            ],
          ),
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: onConfirm,
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, AppSpacing.controlHeight),
          ),
          child: const Text('تأكيد المعاينة'),
        ),
        const SizedBox(height: 16),
        Row(
          spacing: 18,
          children: [
            Expanded(
              child: FilledButton(
                onPressed: onRetry,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                child: const Text(
                  'إعادة المعاينة',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            Expanded(
              child: OutlinedButton(
                onPressed: onEdit,
                style: OutlinedButton.styleFrom(
                  backgroundColor: colors.surface,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                child: const Text('تعديل يدويًا', textAlign: TextAlign.center),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({
    required this.label,
    required this.value,
    this.money = false,
    this.color,
  });

  final String label;
  final String value;
  final bool money;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.outline, width: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.body.copyWith(
                color: colors.brightness == Brightness.dark
                    ? colors.onSurfaceVariant
                    : AppColors.settledAmount,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: money
                ? FittedBox(
                    alignment: Alignment.centerLeft,
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$value ₪',
                      textDirection: TextDirection.ltr,
                      style: AppTextStyles.balance.copyWith(color: color),
                    ),
                  )
                : Text(
                    value,
                    textAlign: TextAlign.end,
                    style: AppTextStyles.sectionTitle.copyWith(color: color),
                  ),
          ),
        ],
      ),
    );
  }
}
