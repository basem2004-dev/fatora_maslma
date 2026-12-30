import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../common/confirmation_dialog.dart';

// نافذة تأكيد استعادة العميل
class RestoreCustomerDialog extends StatelessWidget {
  const RestoreCustomerDialog({super.key, required this.customerName});

  final String customerName;

  static Future<bool?> show(BuildContext context, String customerName) {
    return showDialog<bool>(
      context: context,
      builder: (_) => RestoreCustomerDialog(customerName: customerName),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ConfirmationDialog(
      icon: Icons.replay_rounded,
      iconColor: AppColors.primary,
      iconBackground: AppColors.mint,
      title: 'استعادة العميل؟',
      message: 'سيعود $customerName إلى قائمة العملاء النشطين',
      primaryLabel: 'نعم، استعادة',
      onPrimary: () => Navigator.pop(context, true),
    );
  }
}
