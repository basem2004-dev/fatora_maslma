import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/customer_model.dart';
import 'customer_card.dart';
import 'customer_search_field.dart';

class CustomerPickerSheet extends StatefulWidget {
  const CustomerPickerSheet({super.key, required this.customers});

  final List<CustomerModel> customers;

  @override
  State<CustomerPickerSheet> createState() => _CustomerPickerSheetState();
}

class _CustomerPickerSheetState extends State<CustomerPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final results = widget.customers
        .where((customer) => customer.name.toLowerCase().contains(_query))
        .toList();

    // تبقى نتائج البحث فوق لوحة المفاتيح ويمكن تمريرها على الشاشات الصغيرة.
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
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'اختر العميل',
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
                      const SizedBox(height: 8),
                      CustomerSearchField(
                        hint: 'ابحث بالاسم',
                        onChanged: (value) =>
                            setState(() => _query = value.trim().toLowerCase()),
                      ),
                    ],
                  ),
                ),
              ),
              if (results.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'لا يوجد عميل بهذا الاسم',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  sliver: SliverList.separated(
                    itemCount: results.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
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
