import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/customer_model.dart';
import 'transaction_card.dart';
import 'transaction_details_dialog.dart';
import '../common/custom_text.dart';

// سجل المعاملات في شاشة تفاصيل العميل
class TransactionHistory extends StatelessWidget {
  const TransactionHistory({super.key, required this.customer});

  final CustomerModel customer;

  @override
  Widget build(BuildContext context) {
    final transactions = customer.transactions;
    if (transactions.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.payments_outlined,
                size: 44,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
              const Gap(18),
              const CustomText(
                text: 'لا توجد معاملات بعد',
                style: AppTextStyles.sectionTitle,
              ),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontal,
        0,
        AppSpacing.pageHorizontal,
        24,
      ),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: CustomText(
                text: 'سجل المعاملات',
                style: customer.isArchived
                    ? AppTextStyles.screenTitle
                    : AppTextStyles.sectionTitle,
              ),
            ),
          ),
          SliverList.separated(
            itemCount: transactions.length,
            separatorBuilder: (_, _) => const Gap(10),
            itemBuilder: (context, index) {
              final transaction = transactions[index];
              return TransactionCard(
                transaction: transaction,
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (_) => TransactionDetailsDialog(
                    customerName: customer.name,
                    transaction: transaction,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
