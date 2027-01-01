import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/name_formatter.dart';
import '../../models/customer_model.dart';
import '../common/custom_button.dart';
import '../common/custom_text.dart';
import '../common/empty_state.dart';
import 'customer_card.dart';
import 'customer_search_field.dart';

// قائمة اختيار العميل عند تسجيل معاملة
class CustomerPickerSheet extends StatefulWidget {
  const CustomerPickerSheet({
    super.key,
    required this.customers,
    required this.onAddCustomer,
  });

  final List<CustomerModel> customers;
  final Future<CustomerModel?> Function() onAddCustomer;

  @override
  State<CustomerPickerSheet> createState() => _CustomerPickerSheetState();
}

class _CustomerPickerSheetState extends State<CustomerPickerSheet> {
  String _query = '';

  // إضافة عميل جديد واختياره مباشرة
  Future<void> _addCustomer() async {
    FocusScope.of(context).unfocus();
    final customer = await widget.onAddCustomer();
    if (!mounted || customer == null) return;
    Navigator.pop(context, customer);
  }

  @override
  Widget build(BuildContext context) {
    final results = widget.customers
        .where(
          (customer) => NameFormatter.normalize(customer.name).contains(_query),
        )
        .toList();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.67,
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageHorizontal,
                    16,
                    AppSpacing.pageHorizontal,
                    4,
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 175,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.customerPickerHandle,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const Gap(14),
                      Row(
                        children: [
                          const Expanded(
                            child: CustomText(
                              text: 'اختر العميل',
                              style: AppTextStyles.screenTitle,
                            ),
                          ),
                          IconButton(
                            tooltip: 'إغلاق',
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.close, size: 18),
                          ),
                        ],
                      ),
                      const Gap(8),
                      // خانة البحث
                      CustomerSearchField(
                        hint: 'ابحث بالاسم',
                        onChanged: (value) => setState(
                          () => _query = NameFormatter.normalize(value),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // لا توجد نتيجة: زر إضافة عميل جديد
              if (results.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.search_rounded,
                    radius: 46,
                    title: 'لا يوجد عميل بهذا الاسم',
                    action: CustomButton(
                      text: 'إضافة عميل جديد',
                      onTap: _addCustomer,
                      textStyle: AppTextStyles.sectionTitle,
                      width: 170,
                      height: 48,
                    ),
                  ),
                )
              else
                // قائمة العملاء
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  sliver: SliverList.separated(
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const Gap(10),
                    itemBuilder: (context, index) {
                      final customer = results[index];
                      return CustomerCard(
                        customer: customer,
                        inPicker: true,
                        onTap: () => Navigator.pop(context, customer),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
