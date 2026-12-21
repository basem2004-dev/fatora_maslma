import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/customer_model.dart';

class CustomerCard extends StatelessWidget {
  const CustomerCard({
    super.key,
    required this.customer,
    this.onTap,
    this.onRestore,
    this.inPicker = false,
  });

  final CustomerModel customer;
  final VoidCallback? onTap;
  final VoidCallback? onRestore;
  final bool inPicker;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final mintAvatar = inPicker || customer.isArchived;
    final String label;
    final Color color;
    if (customer.status == CustomerStatus.debt) {
      label = 'عليه';
      color = AppColors.debtAmount;
    } else if (customer.status == CustomerStatus.credit) {
      label = 'له';
      color = isDark ? AppColors.darkHelperText : AppColors.credit;
    } else {
      label = 'مسدد';
      color = isDark
          ? AppColors.darkSettledBalance
          : AppColors.lightSettledBalance;
    }

    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: isDark && !mintAvatar
                ? AppColors.darkPrimaryContainer
                : AppColors.mint,
            foregroundColor: mintAvatar
                ? AppColors.lightTextPrimary
                : theme.colorScheme.onSurface,
            child: Text(
              customer.name.characters.first,
              style: AppTextStyles.customerName,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer.name,
                  style: AppTextStyles.customerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (customer.phone != null)
                  Text(
                    customer.phone!,
                    textDirection: TextDirection.ltr,
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (onRestore != null)
            TextButton(
              onPressed: onRestore,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.mint,
                foregroundColor: AppColors.primary,
                minimumSize: const Size(71, 26),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 2,
                ),
                textStyle: AppTextStyles.body,
                shape: const StadiumBorder(),
              ),
              child: const Text('استعادة'),
            )
          else
            Flexible(
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text.rich(
                      TextSpan(
                        text: customer.balance,
                        children: const [
                          TextSpan(text: ' ₪', style: AppTextStyles.caption),
                        ],
                      ),
                      textDirection: TextDirection.ltr,
                      style: AppTextStyles.balance.copyWith(
                        color: color,
                        height: 1.25,
                      ),
                    ),
                  ),
                  Text(
                    label,
                    style: AppTextStyles.customerName.copyWith(
                      color: color,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );

    final tile = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: content,
    );
    return inPicker ? tile : Card(child: tile);
  }
}
