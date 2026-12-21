import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

import '../../components/common/empty_state.dart';
import '../../components/customer/archive_notice.dart';
import '../../components/customer/customer_card.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/customer_model.dart';

class ArchivedCustomersScreen extends StatelessWidget {
  const ArchivedCustomersScreen({
    super.key,
    required this.customers,
    required this.onCustomerTap,
    required this.onRestore,
  });

  final List<CustomerModel> customers;
  final ValueChanged<CustomerModel> onCustomerTap;
  final ValueChanged<CustomerModel> onRestore;

  @override
  Widget build(BuildContext context) {
    if (customers.isEmpty) {
      return const EmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'لا يوجد عملاء مؤرشفون',
        description: 'العملاء الذين تؤرشفهم يظهرون هنا',
      );
    }

    final count = MaterialLocalizations.of(context)
        .formatDecimal(customers.length);
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageHorizontal,
              32,
              AppSpacing.pageHorizontal,
              20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ArchiveNotice(),
                const SizedBox(height: 26),
                Text(
                  'مؤرشفون ($count)',
                  style: AppTextStyles.sectionTitle.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageHorizontal,
            0,
            AppSpacing.pageHorizontal,
            24,
          ),
          sliver: SliverList.separated(
            itemCount: customers.length,
            separatorBuilder: (_, _) => const SizedBox(height: 20),
            itemBuilder: (_, index) {
              final customer = customers[index];
              return CustomerCard(
                customer: customer,
                onTap: () => onCustomerTap(customer),
                onRestore: () => onRestore(customer),
              );
            },
          ),
        ),
      ],
    );
  }
}
