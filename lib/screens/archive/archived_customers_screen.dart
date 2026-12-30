import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../components/common/custom_text.dart';
import '../../components/common/empty_state.dart';
import '../../components/customer/archive_notice.dart';
import '../../components/customer/customer_card.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/customer_model.dart';

// شاشة العملاء المؤرشفين
class ArchivedCustomersScreen extends StatefulWidget {
  const ArchivedCustomersScreen({
    super.key,
    required this.customers,
    required this.onCustomerTap,
    required this.onRestore,
  });

  final List<CustomerModel> customers;
  final Future<bool> Function(CustomerModel) onCustomerTap;
  final Future<bool> Function(CustomerModel) onRestore;

  @override
  State<ArchivedCustomersScreen> createState() =>
      _ArchivedCustomersScreenState();
}

class _ArchivedCustomersScreenState extends State<ArchivedCustomersScreen> {
  bool _busy = false;

  Future<void> _handleAction(Future<bool> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final restored = await action();
      if (mounted && restored) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(
          title: const CustomText(text: 'العملاء المؤرشفون'),
          toolbarHeight: AppSpacing.appBarHeight,
        ),
        body: SafeArea(top: false, child: _buildCustomers(context)),
      ),
    );
  }

  // قائمة العملاء المؤرشفين
  Widget _buildCustomers(BuildContext context) {
    final customers = widget.customers;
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
                // تنبيه الأرشيف
                const ArchiveNotice(),
                const Gap(26),
                CustomText(
                  text: 'مؤرشفون ($count)',
                  style: AppTextStyles.sectionTitle,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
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
            separatorBuilder: (_, _) => const Gap(20),
            itemBuilder: (_, index) {
              final customer = customers[index];
              return CustomerCard(
                customer: customer,
                // فتح تفاصيل العميل
                onTap: () =>
                    _handleAction(() => widget.onCustomerTap(customer)),
                // زر استعادة العميل
                onRestore: () =>
                    _handleAction(() => widget.onRestore(customer)),
              );
            },
          ),
        ),
      ],
    );
  }
}
