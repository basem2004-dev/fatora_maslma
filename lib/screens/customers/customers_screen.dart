import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../components/common/custom_button.dart';
import '../../components/common/custom_text.dart';
import '../../components/common/empty_state.dart';
import '../../components/customer/customer_card.dart';
import '../../components/customer/customer_search_field.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/name_formatter.dart';
import '../../models/customer_model.dart';

// شاشة العملاء
class CustomersScreen extends StatefulWidget {
  static const addButtonSpace = 88.0;

  const CustomersScreen({
    super.key,
    required this.customers,
    required this.onCustomerTap,
    required this.onAddCustomer,
  });

  final List<CustomerModel> customers;
  final ValueChanged<CustomerModel> onCustomerTap;
  final VoidCallback onAddCustomer;

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    // العملاء المطابقون للبحث
    final customers = _query.isEmpty
        ? widget.customers
        : widget.customers
              .where(
                (customer) =>
                    NameFormatter.normalize(customer.name).contains(_query),
              )
              .toList();
    final searching = _query.isNotEmpty;
    final colors = Theme.of(context).colorScheme;

    return Stack(
      children: [
        CustomScrollView(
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
                // خانة البحث عن عميل
                child: CustomerSearchField(
                  onChanged: (value) =>
                      setState(() => _query = NameFormatter.normalize(value)),
                ),
              ),
            ),
            // رسالة عدم وجود عملاء
            if (customers.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  radius: 78,
                  icon: searching
                      ? Icons.search_rounded
                      : Icons.person_outline_rounded,
                  title: searching
                      ? 'لا يوجد عميل بهذا الاسم'
                      : 'لا يوجد عملاء',
                  description: searching
                      ? null
                      : 'ابدأ بإضافة أي عميل لتسجيل ديونه',
                  action: CustomButton(
                    text: searching ? 'إضافة عميل جديد' : 'إضافة أول عميل',
                    onTap: widget.onAddCustomer,
                    textStyle: AppTextStyles.sectionTitle,
                    width: 170,
                    height: 48,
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
                  child: CustomText(
                    text: 'العملاء النشطون',
                    style: AppTextStyles.sectionTitle,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              // قائمة العملاء
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageHorizontal,
                  0,
                  AppSpacing.pageHorizontal,
                  CustomersScreen.addButtonSpace,
                ),
                sliver: SliverList.separated(
                  itemCount: customers.length,
                  itemBuilder: (context, index) => CustomerCard(
                    customer: customers[index],
                    onTap: () => widget.onCustomerTap(customers[index]),
                  ),
                  separatorBuilder: (_, _) => const Gap(32),
                ),
              ),
            ],
          ],
        ),
        // زر عميل جديد
        if (customers.isNotEmpty)
          Positioned(
            left: 24,
            bottom: 16,
            child: SafeArea(
              top: false,
              child: CustomButton(
                text: 'عميل جديد',
                onTap: widget.onAddCustomer,
                textStyle: AppTextStyles.sectionTitle,
                icon: Icons.add,
              ),
            ),
          ),
      ],
    );
  }
}
