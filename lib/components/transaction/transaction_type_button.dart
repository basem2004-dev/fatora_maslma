import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/transaction_type.dart';
import 'transaction_style.dart';

class TransactionTypeButton extends StatelessWidget {
  const TransactionTypeButton({
    super.key,
    required this.type,
    required bool isSelected,
    required this.onPressed,
  }) : isSelected = isSelected;

  const TransactionTypeButton.shortcut({
    super.key,
    required this.type,
    required this.onPressed,
  }) : isSelected = null;

  final TransactionType type;
  final bool? isSelected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isShortcut = isSelected == null;
    final highlighted = isSelected ?? true;
    final label = TransactionStyle.label(type, short: isShortcut);
    Color accent;
    Color background;
    switch (type) {
      case TransactionType.debt:
        accent = AppColors.debt;
        background = AppColors.debtContainer;
        break;
      case TransactionType.payment:
        accent = AppColors.payment;
        background = AppColors.paymentContainer;
        break;
      case TransactionType.paid:
        accent = AppColors.paid;
        background = AppColors.paidContainer;
        break;
    }

    final border = colors.brightness == Brightness.dark
        ? BorderSide.none
        : BorderSide(color: colors.outline, width: 0.5);

    final Color textColor;
    if (isShortcut && type == TransactionType.debt) {
      textColor = accent;
    } else if (highlighted) {
      textColor = AppColors.lightTextPrimary;
    } else {
      textColor = colors.onSurface;
    }

    return Semantics(
      selected: isSelected,
      inMutuallyExclusiveGroup: !isShortcut,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, AppSpacing.controlHeight),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          textStyle: AppTextStyles.transactionType,
          backgroundColor: highlighted ? background : colors.surface,
          foregroundColor: textColor,
          side: highlighted ? BorderSide(color: accent, width: 2) : border,
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}
