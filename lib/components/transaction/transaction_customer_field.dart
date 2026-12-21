import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/customer_model.dart';

class TransactionCustomerField extends StatelessWidget {
  const TransactionCustomerField({
    super.key,
    required this.customer,
    required this.onTap,
  });

  final CustomerModel? customer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final selected = customer;
    Color balanceColor;
    switch (selected?.status) {
      case CustomerStatus.debt:
        balanceColor = AppColors.debtAmount;
        break;
      case CustomerStatus.credit:
        balanceColor = colors.onPrimaryContainer;
        break;
      case CustomerStatus.settled:
      case null:
        balanceColor = colors.onSurface;
        break;
    }

    return Semantics(
      button: onTap != null,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.outline, width: 0.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.controlHeight,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: Row(
              children: [
                if (selected == null)
                  const Expanded(
                    child: Text('اختر العميل', style: AppTextStyles.body),
                  )
                else ...[
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.mint,
                    foregroundColor: AppColors.lightTextPrimary,
                    child: Text(
                      selected.name.characters.first,
                      style: AppTextStyles.customerName,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selected.name,
                          style: AppTextStyles.customerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'الرصيد الحالي',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text.rich(
                        TextSpan(
                          text: selected.status == CustomerStatus.credit
                              ? '-${selected.balance}'
                              : selected.balance,
                          children: const [
                            TextSpan(text: ' ₪', style: AppTextStyles.caption),
                          ],
                        ),
                        textDirection: TextDirection.ltr,
                        style: AppTextStyles.balance.copyWith(
                          color: balanceColor,
                        ),
                      ),
                    ),
                  ),
                ],
                if (onTap != null) ...[
                  const SizedBox(width: 8),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: colors.onSurfaceVariant,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
