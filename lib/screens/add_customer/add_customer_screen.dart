import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

import '../../components/customer/customer_form.dart';
import '../../repositories/fatora_repository.dart';
import '../../components/common/custom_text.dart';

// شاشة إضافة عميل
class AddCustomerScreen extends StatelessWidget {
  const AddCustomerScreen({
    super.key,
    required this.repository,
    this.initialName,
  });

  final FatoraRepository repository;
  final String? initialName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const CustomText(text: 'إضافة عميل'),
        toolbarHeight: AppSpacing.appBarHeight,
        titleSpacing: 0,
      ),
      body: CustomerForm(
        initialName: initialName,
        onSubmit: repository.addCustomer,
      ),
    );
  }
}
