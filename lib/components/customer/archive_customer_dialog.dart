import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/customer_model.dart';
import '../common/confirmation_dialog.dart';

enum ArchiveAction { archive, recordPayment }

// نافذة أرشفة العميل
class ArchiveCustomerDialog extends StatelessWidget {
  const ArchiveCustomerDialog({super.key, required this.customer});

  final CustomerModel customer;

  @override
  Widget build(BuildContext context) {
    // لا يُؤرشف العميل إلا إذا كان رصيده صفرًا
    if (customer.status != CustomerStatus.settled) {
      final hasDebt = customer.status == CustomerStatus.debt;
      return ConfirmationDialog(
        icon: Icons.warning_amber_rounded,
        iconColor: AppColors.error,
        iconBackground: AppColors.debtContainer,
        title: 'لا يمكن الأرشفة',
        message: hasDebt
            ? 'رصيد هذا العميل غير صفري\nسدّد الرصيد بالكامل ثم أعد المحاولة'
            : 'لهذا العميل رصيد دائن. يجب تسوية الرصيد قبل الأرشفة.',
        primaryLabel: 'حسنًا، فهمت',
        onPrimary: () => Navigator.pop(context),
        secondaryLabel: hasDebt ? 'تسجيل دفعة' : null,
        onSecondary: () => Navigator.pop(context, ArchiveAction.recordPayment),
      );
    }

    return ConfirmationDialog(
      icon: Icons.inventory_2_outlined,
      iconColor: AppColors.archiveIcon,
      iconBackground: AppColors.paidContainer,
      title: 'أرشفة العميل؟',
      message:
          'سينتقل ${customer.name} إلى الأرشيف\nوسيظل سجل المعاملات ظاهرًا',
      primaryLabel: 'نعم، أرشفة',
      onPrimary: () => Navigator.pop(context, ArchiveAction.archive),
    );
  }
}
