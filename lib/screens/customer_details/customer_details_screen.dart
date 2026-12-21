import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

import '../../components/customer/archive_customer_dialog.dart';
import '../../components/customer/archive_notice.dart';
import '../../components/customer/customer_balance_card.dart';
import '../../components/customer/restore_customer_dialog.dart';
import '../../components/transaction/transaction_history.dart';
import '../../components/transaction/transaction_type_button.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/customer_model.dart';
import '../../models/transaction_type.dart';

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
        title: const Text('تفاصيل العميل'),
        toolbarHeight: AppSpacing.appBarHeight,
        actions: [
          IconButton(
            tooltip: 'تعديل العميل',
            icon: const Icon(Icons.edit_outlined),
            onPressed: onEditCustomer,
          ),
          const SizedBox(width: 12),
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
                    CustomerBalanceCard(customer: customer),
                    const SizedBox(height: 32),
                    if (customer.isArchived)
                      const ArchiveNotice(inDetails: true)
                    else
                      Row(
                        spacing: 28,
                        children: [
                          for (final type in TransactionType.values)
                            Expanded(
                              child: TransactionTypeButton.shortcut(
                                type: type,
                                onPressed: () => onRecordTransaction(type),
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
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
            child: customer.isArchived
                ? FilledButton(
                    onPressed: () => _changeArchiveStatus(context),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, AppSpacing.controlHeight),
                      textStyle: AppTextStyles.screenTitle,
                    ),
                    child: const Text('استعادة العميل'),
                  )
                : OutlinedButton(
                    onPressed: () => _changeArchiveStatus(context),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, AppSpacing.controlHeight),
                      backgroundColor: colors.surface,
                      side: BorderSide(color: colors.onSurface, width: 0.5),
                      textStyle: AppTextStyles.screenTitle,
                    ),
                    child: const Text('أرشفة العميل'),
                  ),
          ),
        ),
      ),
    );
  }
}
