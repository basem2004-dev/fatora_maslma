import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/customer_model.dart';
import '../common/custom_text.dart';

// بطاقة رصيد العميل في شاشة التفاصيل
class CustomerBalanceCard extends StatelessWidget {
  const CustomerBalanceCard({super.key, required this.customer});

  final CustomerModel customer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final String label;
    final Color labelColor;
    final Color amountColor;
    // النص واللون حسب حالة الرصيد
    if (customer.status == CustomerStatus.debt) {
      label = 'عليه دين';
      labelColor = AppColors.debtAmount;
      amountColor = labelColor;
    } else if (customer.status == CustomerStatus.credit) {
      label = 'له رصيد';
      labelColor = isDark ? AppColors.darkHelperText : AppColors.credit;
      amountColor = labelColor;
    } else {
      label = 'الحساب مسدد';
      labelColor = isDark ? AppColors.darkHelperText : AppColors.primary;
      amountColor = isDark
          ? AppColors.darkSettledBalance
          : AppColors.settledAmount;
    }

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outline, width: 0.5),
      ),
      child: Column(
        children: [
          // اسم العميل ورقم هاتفه
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.mint,
                  foregroundColor: AppColors.lightTextPrimary,
                  child: CustomText(
                    text: customer.name.characters.first,
                    style: AppTextStyles.customerName,
                  ),
                ),
                const Gap(14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(
                        text: customer.name,
                        style: AppTextStyles.customerName,
                      ),
                      if (customer.phone != null)
                        CustomText(
                          text: customer.phone!,
                          textDirection: TextDirection.ltr,
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 0.5, color: colors.outline),
          // الرصيد الحالي
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(
                        text: 'الرصيد الحالي',
                        style: AppTextStyles.navigationLabel,
                        color: colors.onSurfaceVariant,
                      ),
                      CustomText(
                        text: label,
                        style: AppTextStyles.navigationLabel,
                        color: labelColor,
                      ),
                    ],
                  ),
                ),
                const Gap(8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: CustomText(
                      text: '${customer.balance} ₪',
                      textDirection: TextDirection.ltr,
                      style: AppTextStyles.balance,
                      color: amountColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
