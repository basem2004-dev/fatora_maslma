import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

import '../../components/customer/customer_form.dart';
import '../../models/customer_model.dart';

class AddCustomerScreen extends StatelessWidget {
  const AddCustomerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة عميل'),
        toolbarHeight: AppSpacing.appBarHeight,
        titleSpacing: 0,
      ),
      body: CustomerForm(
        onSubmit: (name, phone) {
          final customer = CustomerModel(name: name, phone: phone);
          Navigator.pop(context, customer);
        },
      ),
    );
  }
}
