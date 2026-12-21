import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

import '../../components/common/app_bottom_navigation_bar.dart';
import '../../components/customer/restore_customer_dialog.dart';
import '../../models/customer_model.dart';
import '../../models/transaction_type.dart';
import '../add_customer/add_customer_screen.dart';
import '../archive/archived_customers_screen.dart';
import '../customer_details/customer_details_screen.dart';
import '../customers/customers_screen.dart';
import '../edit_customer/edit_customer_screen.dart';
import '../home/home_screen.dart';
import '../transactions/record_transaction_screen.dart';
import 'preview_data.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // تغييرات البطاقات تخص المعاينة الحالية فقط.
  final _customers = [...PreviewData.customers];

  Iterable<CustomerModel> get _activeCustomers =>
      _customers.where((customer) => !customer.isArchived);

  Future<CustomerModel?> _addCustomer({bool showCustomers = true}) async {
    FocusScope.of(context).unfocus();
    final customer = await Navigator.push<CustomerModel>(
      context,
      MaterialPageRoute(builder: (_) => const AddCustomerScreen()),
    );
    if (!mounted || customer == null) return null;

    setState(() {
      _customers.insert(0, customer);
      if (showCustomers) _currentIndex = 1;
    });

    _showSuccess('تمت إضافة العميل للمعاينة');
    return customer;
  }

  Future<void> _editCustomer(CustomerModel customer) async {
    final updated = await Navigator.push<CustomerModel>(
      context,
      MaterialPageRoute(builder: (_) => EditCustomerScreen(customer: customer)),
    );
    if (!mounted || updated == null) return;
    if (customer.name == updated.name && customer.phone == updated.phone)
      return;

    final index = _customers.indexOf(customer);
    if (index == -1) return;
    setState(() => _customers[index] = updated);
    _showSuccess('تم تعديل بيانات العميل للمعاينة');
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          margin: const EdgeInsets.fromLTRB(30, 0, 30, 18),
          content: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_rounded, color: Colors.white),
              const SizedBox(width: 14),
              Flexible(child: Text(message)),
            ],
          ),
        ),
      );
  }

  Future<void> _openTransactionScreen({
    CustomerModel? customer,
    TransactionType type = TransactionType.debt,
  }) async {
    final confirmed = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => RecordTransactionScreen(
          customers: _activeCustomers,
          initialCustomer: customer,
          initialType: type,
          onAddCustomer: () => _addCustomer(showCustomers: false),
        ),
      ),
    );
    if (mounted && confirmed == true) {
      _showSuccess('اكتملت المعاينة دون حفظ المعاملة');
    }
  }

  Future<void> _openCustomerDetails(CustomerModel customer) async {
    FocusScope.of(context).unfocus();
    final index = _customers.indexOf(customer);
    if (index == -1) return;
    final confirmed = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => StatefulBuilder(
          builder: (context, refreshDetails) {
            final current = _customers[index];
            return CustomerDetailsScreen(
              customer: current,
              onEditCustomer: () async {
                await _editCustomer(current);
                if (context.mounted) refreshDetails(() {});
              },
              onRecordTransaction: (type) =>
                  _openTransactionScreen(customer: current, type: type),
            );
          },
        ),
      ),
    );
    if (mounted && confirmed == true) {
      _showArchiveState(index, !customer.isArchived);
    }
  }

  Future<void> _restoreCustomer(CustomerModel customer) async {
    final confirmed = await RestoreCustomerDialog.show(context, customer.name);
    if (mounted && confirmed == true)
      _showArchiveState(_customers.indexOf(customer), false);
  }

  void _showArchiveState(int index, bool archived) {
    if (index == -1) return;
    setState(() {
      _customers[index] = _customers[index].withArchiveStatus(archived);
      _currentIndex = archived ? 2 : 1;
    });
    _showSuccess(
      archived ? 'تمت الأرشفة في المعاينة' : 'تمت الاستعادة في المعاينة',
    );
  }

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    FocusScope.of(context).unfocus();
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final activeCustomers = _activeCustomers.toList();
    final archivedCustomers = _customers
        .where((item) => item.isArchived)
        .toList();
    // زر الرجوع يعيد المستخدم إلى الرئيسية قبل الخروج من التطبيق.
    return PopScope<void>(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _currentIndex != 0) _selectTab(0);
      },
      child: Scaffold(
        appBar: _currentIndex == 0
            ? null
            : AppBar(
                title: Text(
                  _currentIndex == 1 ? 'العملاء' : 'العملاء المؤرشفون',
                ),
                toolbarHeight: AppSpacing.appBarHeight,
                titleSpacing: 32,
              ),
        // نحتفظ بحالة كل تبويب عند الانتقال إلى تبويب آخر.
        body: IndexedStack(
          index: _currentIndex,
          sizing: StackFit.expand,
          children: [
            HomeScreen(
              activeCustomerCount: activeCustomers.length,
              totalDebt: PreviewData.totalDebt,
              recentTransactions: PreviewData.recentTransactions,
              onRecordTransactionTap: _openTransactionScreen,
              onAddCustomerTap: _addCustomer,
              onCustomersTap: () => _selectTab(1),
              onArchiveTap: () => _selectTab(2),
            ),
            CustomersScreen(
              // بعد الإضافة نعرض القائمة كاملة حتى لو كان البحث السابق لا يطابق الاسم.
              key: ValueKey(activeCustomers.length),
              customers: activeCustomers,
              onCustomerTap: _openCustomerDetails,
              onAddCustomerTap: _addCustomer,
            ),
            ArchivedCustomersScreen(
              customers: archivedCustomers,
              onCustomerTap: _openCustomerDetails,
              onRestore: _restoreCustomer,
            ),
          ],
        ),
        bottomNavigationBar: AppBottomNavigationBar(
          currentIndex: _currentIndex,
          onTabSelected: _selectTab,
        ),
      ),
    );
  }
}
