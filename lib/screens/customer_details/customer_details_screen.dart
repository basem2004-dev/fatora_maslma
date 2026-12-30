import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../components/common/custom_button.dart';
import '../../components/customer/archive_customer_dialog.dart';
import '../../components/customer/archive_notice.dart';
import '../../components/customer/customer_balance_card.dart';
import '../../components/customer/restore_customer_dialog.dart';
import '../../components/transaction/transaction_history.dart';
import '../../components/transaction/transaction_type_button.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/customer_model.dart';
import '../../models/transaction_type.dart';
import '../../components/common/custom_text.dart';

// شاشة تفاصيل العميل
class CustomerDetailsScreen extends StatelessWidget {
  const CustomerDetailsScreen({
    super.key,
    required this.customer,
    required this.onEditCustomer,
    required this.onRecordTransaction,
  });

  final CustomerModel customer;
  final VoidCallback onEditCustomer;
  final ValueChanged<TransactionType> onRecordTransaction;

  // أرشفة العميل أو استعادته
  Future<void> _changeArchiveStatus(BuildContext context) async {
    if (customer.isArchived) {
      final confirmed = await RestoreCustomerDialog.show(
        context,
        customer.name,
      );
      if (context.mounted && confirmed == true) Navigator.pop(context, true);
      return;
    }

    final action = await showDialog<ArchiveAction>(
      context: context,
      builder: (_) => ArchiveCustomerDialog(customer: customer),
    );
    if (!context.mounted) return;
    if (action == ArchiveAction.recordPayment) {
      onRecordTransaction(TransactionType.payment);
    } else if (action == ArchiveAction.archive) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const CustomText(text: 'تفاصيل العميل'),
        toolbarHeight: AppSpacing.appBarHeight,
        actions: customer.isArchived
            ? null
            : [
                // زر تعديل العميل
                IconButton(
                  tooltip: 'تعديل العميل',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: onEditCustomer,
                ),
                const Gap(12),
              ],
      ),
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageHorizontal,
                  36,
                  AppSpacing.pageHorizontal,
                  28,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // بطاقة رصيد العميل
                    CustomerBalanceCard(customer: customer),
                    const Gap(32),
                    if (customer.isArchived)
                      const ArchiveNotice(inDetails: true)
                    else
                      // أزرار دين ودفعة ومدفوع
                      Row(
                        children: [
                          for (final type in TransactionType.values) ...[
                            if (type.index > 0) const Gap(28),
                            Expanded(
                              child: TransactionTypeButton.shortcut(
                                type: type,
                                onPressed: () => onRecordTransaction(type),
                              ),
                            ),
                          ],
                        ],
                      ),
                  ],
                ),
              ),
            ),
            // سجل معاملات العميل
            TransactionHistory(customer: customer),
          ],
        ),
      ),
      bottomNavigationBar: ColoredBox(
        color: theme.brightness == Brightness.dark
            ? theme.scaffoldBackgroundColor
            : colors.surface,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageHorizontal,
              vertical: 17,
            ),
            // زر أرشفة العميل أو استعادته
            child: CustomButton(
              text: customer.isArchived ? 'استعادة العميل' : 'أرشفة العميل',
              onTap: () => _changeArchiveStatus(context),
              outlined: !customer.isArchived,
              color: customer.isArchived ? colors.primary : colors.surface,
              side: BorderSide(color: colors.onSurface, width: 0.5),
              height: AppSpacing.controlHeight,
              textStyle: AppTextStyles.screenTitle,
            ),
          ),
        ),
      ),
    );
  }
}
