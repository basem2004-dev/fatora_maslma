import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/transaction_type.dart';
import '../common/custom_text.dart';
import 'transaction_style.dart';

// نافذة بيانات المعاملة، وتُستخدم للتأكيد وللتفاصيل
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
            const Gap(12),
            CustomText(
              text: title,
              style: AppTextStyles.screenTitle,
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const Gap(8),
              CustomText(text: subtitle!, style: AppTextStyles.navigationLabel),
            ],
            const Gap(16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  _ReviewRow(label: 'العميل', value: customerName),
                  const Gap(6),
                  _ReviewRow(
                    label: 'النوع',
                    value: TransactionStyle.label(type),
                    color: TransactionStyle.reviewColor(type, colors),
                  ),
                  const Gap(6),
                  _ReviewRow(
                    label: 'المبلغ',
                    value: '$amount ₪',
                    isNumeric: true,
                  ),
                  const Gap(6),
                  _ReviewRow(
                    label: 'الرصيد بعد العملية',
                    value: TransactionStyle.balance(balanceAfter),
                    isNumeric: true,
                  ),
                  if (date != null) ...[
                    const Gap(6),
                    _ReviewRow(
                      label: 'التاريخ',
                      value: DateFormatter.dayMonthYear(date),
                      isNumeric: true,
                    ),
                    const Gap(6),
                    _ReviewRow(
                      label: 'الوقت',
                      value: TimeOfDay.fromDateTime(date).format(context),
                    ),
                  ],
                  if (description.isNotEmpty) ...[
                    const Gap(6),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Divider(),
                        const CustomText(
                          text: 'الوصف',
                          style: AppTextStyles.navigationLabel,
                        ),
                        CustomText(
                          text: description,
                          style: AppTextStyles.fieldLabel,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const Gap(24),
            SizedBox(
              width: 193,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < actions.length; i++) ...[
                    if (i > 0) const Gap(12),
                    actions[i],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// سطر فيه عنوان وقيمة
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
    final valueText = CustomText(
      text: value,
      textAlign: TextAlign.left,
      textDirection: isNumeric ? TextDirection.ltr : TextDirection.rtl,
      style: AppTextStyles.transactionType,
      color: color,
    );
    return Row(
      children: [
        Expanded(
          child: CustomText(text: label, style: AppTextStyles.navigationLabel),
        ),
        const Gap(8),
        Expanded(
          child: isNumeric
              ? FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: valueText,
                )
              : valueText,
        ),
      ],
    );
  }
}
