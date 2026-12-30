import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_text_styles.dart';
import '../../models/recent_transaction.dart';
import '../common/custom_text.dart';
import '../transaction/transaction_style.dart';

// صف معاملة واحدة من آخر المعاملات
class RecentTransactionRow extends StatelessWidget {
  const RecentTransactionRow({super.key, required this.transaction});

  final RecentTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final label = TransactionStyle.label(transaction.type, short: true);
    final color = TransactionStyle.reviewColor(transaction.type, colors);

    return Row(
      children: [
        CircleAvatar(radius: 4, backgroundColor: color),
        const Gap(8),
        Expanded(
          flex: 5,
          child: CustomText(
            text: transaction.customerName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            weight: FontWeight.w600,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: CustomText(
            text: label,
            textAlign: TextAlign.center,
            color: color,
          ),
        ),
        Expanded(
          flex: 4,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerEnd,
            child: Text.rich(
              TextSpan(
                text: transaction.amount,
                children: const [
                  TextSpan(text: ' ₪', style: AppTextStyles.caption),
                ],
              ),
              textDirection: TextDirection.ltr,
              style: AppTextStyles.sectionTitle.copyWith(
                color: colors.onSurface,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
