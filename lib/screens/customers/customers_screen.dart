import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

import '../../components/common/empty_state.dart';
import '../../components/customer/customer_card.dart';
import '../../components/customer/customer_search_field.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/customer_model.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({
    super.key,
    required this.customers,
    required this.onCustomerTap,
    required this.onAddCustomerTap,
  });

  final List<CustomerModel> customers;
  final ValueChanged<CustomerModel> onCustomerTap;
  final VoidCallback onAddCustomerTap;

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final customers = _query.isEmpty
        ? widget.customers
        : widget.customers
              .where((customer) => customer.name.toLowerCase().contains(_query))
              .toList();
    final searching = _query.isNotEmpty;
    final colors = Theme.of(context).colorScheme;

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageHorizontal,
              32,
              AppSpacing.pageHorizontal,
              22,
            ),
            child: CustomerSearchField(
              onChanged: (value) =>
                  setState(() => _query = value.trim().toLowerCase()),
            ),
          ),
        ),
        if (customers.isEmpty)
          SliverFillRemaining(
            child: EmptyState(
              radius: 98,
              icon: searching
                  ? Icons.search_rounded
                  : Icons.person_outline_rounded,
              title: searching ? 'لا يوجد عميل بهذا الاسم' : 'لا يوجد عملاء',
              description: searching
                  ? 'تأكد من كتابة الاسم بشكل صحيح'
                  : 'ابدأ بإضافة أول عميل لتسجيل ديونه',
              action: FilledButton(
                onPressed: widget.onAddCustomerTap,
                style: FilledButton.styleFrom(minimumSize: const Size(193, 55)),
                child: Text(searching ? 'إضافة عميل جديد' : 'إضافة أول عميل'),
              ),
            ),
          )
        else ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                0,
                AppSpacing.pageHorizontal,
                30,
              ),
              child: Text(
                'العملاء النشطون',
                style: AppTextStyles.sectionTitle.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageHorizontal,
            ),
            sliver: SliverList.separated(
              itemCount: customers.length,
              itemBuilder: (context, index) => CustomerCard(
                customer: customers[index],
                onTap: () => widget.onCustomerTap(customers[index]),
              ),
              separatorBuilder: (_, _) => const SizedBox(height: 32),
            ),
          ),
          SliverToBoxAdapter(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
                child: FilledButton.icon(
                  onPressed: widget.onAddCustomerTap,
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.add),
                  label: const Text(
                    'عميل جديد',
                    style: AppTextStyles.sectionTitle,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
