import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

import '../../components/customer/customer_form.dart';
import '../../models/customer_model.dart';
import '../../repositories/fatora_repository.dart';
import '../../components/common/custom_text.dart';

// شاشة تعديل العميل
class EditCustomerScreen extends StatelessWidget {
  const EditCustomerScreen({
    super.key,
    required this.customer,
    required this.repository,
  });

  final CustomerModel customer;
  final FatoraRepository repository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const CustomText(text: 'تعديل العميل'),
        toolbarHeight: AppSpacing.appBarHeight,
        titleSpacing: 0,
      ),
      body: CustomerForm(
        customer: customer,
        onSubmit: (name, phone) async {
          if (customer.name == name && customer.phone == phone) return customer;
          return repository.updateCustomer(customer, name, phone);
        },
      ),
    );
  }
}
