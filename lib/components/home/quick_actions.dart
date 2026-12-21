import 'package:flutter/material.dart';

import 'customer_action_card.dart';
import 'home_action_tile.dart';

class QuickActions extends StatelessWidget {
  const QuickActions({
    super.key,
    required this.onCustomersTap,
    required this.onArchiveTap,
    required this.onRecordTransactionTap,
    this.onAddCustomerTap,
  });

  final VoidCallback onCustomersTap;
  final VoidCallback onArchiveTap;
  final VoidCallback onRecordTransactionTap;
  final VoidCallback? onAddCustomerTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeActionTile(
          title: 'تسجيل معاملة',
          subtitle: 'دين، دفعة، شراء مدفوع',
          icon: Icons.payments_outlined,
          isPrimary: true,
          onTap: onRecordTransactionTap,
        ),
        const SizedBox(height: 28),
        // يتقاسم الزرّان العرض بالتساوي حتى لو التف النص على سطرين.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: CustomerActionCard(
                  label: 'إضافة عميل',
                  icon: Icons.person_add_alt_1_outlined,
                  onTap: onAddCustomerTap,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: CustomerActionCard(
                  label: 'قائمة العملاء',
                  icon: Icons.person_outline_rounded,
                  onTap: onCustomersTap,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        HomeActionTile(
          title: 'العملاء المؤرشفون',
          subtitle: 'عرض واستعادة العملاء',
          icon: Icons.inventory_2_outlined,
          onTap: onArchiveTap,
        ),
      ],
    );
  }
}
