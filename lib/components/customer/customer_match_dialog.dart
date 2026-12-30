import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_text_styles.dart';
import '../../models/customer_model.dart';
import '../common/custom_button.dart';
import '../common/custom_text.dart';
import 'customer_card.dart';

// نافذة اختيار العميل عند تشابه الأسماء
class CustomerMatchDialog extends StatelessWidget {
  const CustomerMatchDialog({
    super.key,
    required this.spokenName,
    required this.customers,
  });

  final String spokenName;
  final List<CustomerModel> customers;

  // ترجع null إذا لم يختر المستخدم أحدًا
  static Future<CustomerModel?> show(
    BuildContext context,
    String spokenName,
    List<CustomerModel> customers,
  ) {
    return showDialog<CustomerModel>(
      context: context,
      builder: (_) =>
          CustomerMatchDialog(spokenName: spokenName, customers: customers),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(24),
      constraints: const BoxConstraints(maxWidth: 360),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
        child: Column(
          children: [
            const CustomText(
              text: 'أي عميل تقصد؟',
              style: AppTextStyles.sectionTitle,
              textAlign: TextAlign.center,
            ),
            const Gap(8),
            CustomText(
              text: 'الاسم في التسجيل: $spokenName',
              textAlign: TextAlign.center,
            ),
            const Gap(16),
            // الأسماء المتشابهة
            for (final customer in customers)
              CustomerCard(
                customer: customer,
                inPicker: true,
                onTap: () => Navigator.pop(context, customer),
              ),
            const Gap(16),
            // زر عميل آخر
            CustomButton(
              width: 193,
              text: 'عميل آخر',
              outlined: true,
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
