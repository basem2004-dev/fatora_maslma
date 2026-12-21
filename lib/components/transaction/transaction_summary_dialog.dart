import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/transaction_type.dart';

class TransactionSummaryDialog extends StatelessWidget {
  const TransactionSummaryDialog({
    super.key,
    required this.title,
    this.subtitle,
    this.createdAt,
    required this.actions,
    required this.customerName,
    required this.type,
    required this.amount,
    this.balanceAfter,
    required this.description,
  });

  final String title;
  final String? subtitle;
  final DateTime? createdAt;
  final List<Widget> actions;
  final String customerName;
  final TransactionType type;
  final String amount;
  final String? balanceAfter;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final date = createdAt?.toLocal();
    String label;
    Color accent;
    switch (type) {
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
        accent = isDark ? AppColors.paidContainer : AppColors.paid;
        break;
    }

    return Dialog(
      constraints: const BoxConstraints.tightFor(width: 315),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      backgroundColor: isDark ? theme.scaffoldBackgroundColor : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: isDark
            ? BorderSide.none
            : BorderSide(color: colors.outline, width: 0.5),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 42,
              backgroundColor: AppColors.mint,
              child: Icon(
                Icons.payments_outlined,
                color: AppColors.primary,
                size: 44,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: AppTextStyles.screenTitle,
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(subtitle!, style: AppTextStyles.navigationLabel),
            ],
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                spacing: 6,
                children: [
                  _ReviewRow(label: 'العميل', value: customerName),
                  _ReviewRow(label: 'النوع', value: label, color: accent),
                  _ReviewRow(
                    label: 'المبلغ',
                    value: '$amount ₪',
                    isNumeric: true,
                  ),
                  _ReviewRow(
                    label: 'الرصيد بعد العملية',
                    value: balanceAfter == null ? '—' : '$balanceAfter ₪',
                    isNumeric: true,
                  ),
                  if (date != null) ...[
                    _ReviewRow(
                      label: 'التاريخ',
                      value: DateFormatter.dayMonthYear(date),
                      isNumeric: true,
                    ),
                    _ReviewRow(
                      label: 'الوقت',
                      value: TimeOfDay.fromDateTime(date).format(context),
                    ),
                  ],
                  if (description.isNotEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Divider(),
                        const Text(
                          'الوصف',
                          style: AppTextStyles.navigationLabel,
                        ),
                        Text(description, style: AppTextStyles.fieldLabel),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 193,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: actions,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.label,
    required this.value,
    this.isNumeric = false,
    this.color,
  });

  final String label;
  final String value;
  final bool isNumeric;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: AppTextStyles.navigationLabel)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.left,
            textDirection: isNumeric ? TextDirection.ltr : TextDirection.rtl,
            style: AppTextStyles.transactionType.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
