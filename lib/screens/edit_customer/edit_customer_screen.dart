import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

import '../../components/customer/customer_form.dart';
import '../../models/customer_model.dart';

class EditCustomerScreen extends StatelessWidget {
  const EditCustomerScreen({super.key, required this.customer});

  final CustomerModel customer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تعديل العميل'),
        toolbarHeight: AppSpacing.appBarHeight,
        titleSpacing: 0,
      ),
      body: CustomerForm(
        customer: customer,
        onSubmit: (name, phone) {
          final updated = customer.withContact(name: name, phone: phone);
          Navigator.pop(context, updated);
        },
      ),
    );
  }
}
