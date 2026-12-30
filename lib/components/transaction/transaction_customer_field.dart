import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/customer_model.dart';
import '../common/custom_text.dart';

// خانة العميل في شاشة تسجيل المعاملة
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
    var balanceColor = colors.onSurface;
    if (selected?.status == CustomerStatus.debt) {
      balanceColor = AppColors.debtAmount;
    } else if (selected?.status == CustomerStatus.credit) {
      balanceColor = colors.onPrimaryContainer;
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
                    child: CustomText(
                      text: 'اختر العميل',
                      style: AppTextStyles.body,
                    ),
                  )
                else ...[
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.mint,
                    foregroundColor: AppColors.lightTextPrimary,
                    child: CustomText(
                      text: selected.name.characters.first,
                      style: AppTextStyles.customerName,
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: selected.name,
                          style: AppTextStyles.customerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        CustomText(
                          text: 'الرصيد الحالي',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Gap(8),
                  Expanded(
                    flex: 2,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text.rich(
                        TextSpan(
                          text: selected.balance,
                          children: [
                            const TextSpan(
                              text: ' ₪',
                              style: AppTextStyles.caption,
                            ),
                            if (selected.status == CustomerStatus.credit)
                              const TextSpan(text: ' له'),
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
                  const Gap(8),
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
