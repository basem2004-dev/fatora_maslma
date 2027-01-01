//باسم
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../components/common/app_bottom_navigation_bar.dart';
import '../../components/common/custom_button.dart';
import '../../components/common/custom_text.dart';
import '../../components/common/feedback_snack_bar.dart';
import '../../components/customer/customer_match_dialog.dart';
import '../../components/customer/restore_customer_dialog.dart';
import '../../components/transaction/voice_parse_dialog.dart';
import '../../core/network/voice_parser.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/name_formatter.dart';
import '../../core/utils/shekel.dart';
import '../../models/customer_model.dart';
import '../../models/recent_transaction.dart';
import '../../models/transaction_entry.dart';
import '../../models/transaction_type.dart';
import '../../repositories/fatora_repository.dart';
import '../../repositories/store_profile_repository.dart';
import '../../repositories/theme_preference_repository.dart';
import '../add_customer/add_customer_screen.dart';
import '../archive/archived_customers_screen.dart';
import '../backup/backup_screen.dart';
import '../customer_details/customer_details_screen.dart';
import '../customers/customers_screen.dart';
import '../edit_customer/edit_customer_screen.dart';
import '../home/home_screen.dart';
import '../sales/sales_report_screen.dart';
import '../settings/settings_screen.dart';
import '../store_profile/store_profile_screen.dart';
import '../transactions/all_transactions_screen.dart';
import '../transactions/edit_transaction_screen.dart';
import '../transactions/record_transaction_screen.dart';
import '../transactions/voice_transaction_screen.dart';

void _ignoreThemeMode(ThemeMode mode) {}

// الشاشة التي تجمع الرئيسية والعملاء والإعدادات وتتنقل بينها
class MainScreen extends StatefulWidget {
  const MainScreen({
    super.key,
    this.themeMode = ThemeMode.system,
    this.onThemeModeChanged = _ignoreThemeMode,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // رقم الصفحة المفتوحة: 0 الرئيسية، 1 العملاء، 2 الإعدادات
  int _currentIndex = 0;
  int _restoreCount = 0;

  final _repository = FatoraRepository();
  final _storeProfile = StoreProfileRepository();

  List<CustomerModel> get _customers => _repository.customers;
  bool _loading = true;
  bool _loadFailed = false;
  bool _busy = false;
  String _storeName = '';
  String? _todaySales;
  DateTime _salesDay = DateTime.now();
  Timer? _midnightTimer;
  late final AppLifecycleListener _lifecycle;
  ThemeMode _themeMode = ThemeMode.system;
  final _homeRecent = <RecentTransaction>[];

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _checkSalesDay);
    _checkSalesDay();
    _load();
  }

  // تحديث مبيعات اليوم عند بداية يوم جديد
  void _checkSalesDay() {
    final now = DateTime.now();
    if (!DateUtils.isSameDay(_salesDay, now) && !_loading && !_loadFailed) {
      _refreshHomeData();
    }
    _salesDay = now;
    final midnight = DateTime(now.year, now.month, now.day + 1);
    _midnightTimer?.cancel();
    _midnightTimer = Timer(midnight.difference(now), _checkSalesDay);
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  // تحميل البيانات عند فتح التطبيق
  Future<void> _load() async {
    try {
      _storeName = await _storeProfile.loadStoreName() ?? '';
    } catch (_) {
      _storeName = '';
    }
    try {
      _themeMode = await ThemePreferenceRepository().load();
    } catch (_) {
      _themeMode = widget.themeMode;
    }
    try {
      if (FatoraRepository.supported) await _repository.load();
      _loadFailed = false;
    } catch (_) {
      _loadFailed = true;
    }
    if (!_loadFailed) await _refreshHomeData();
    if (mounted) setState(() => _loading = false);
  }

  // تحديث مبيعات اليوم وآخر 3 معاملات
  Future<void> _refreshHomeData() async {
    try {
      final entries = await _loadAllTransactions();
      final today = DateTime.now();
      // مبيعات اليوم هي الديون والمشتريات المدفوعة، بدون الدفعات
      var sales = 0;
      for (final entry in entries) {
        final date = entry.transaction.createdAt;
        if (entry.transaction.type != TransactionType.payment &&
            DateUtils.isSameDay(date, today)) {
          sales += Shekel.parse(entry.transaction.amount) ?? 0;
        }
      }
      // آخر 3 معاملات
      final recent = [
        for (final entry in entries.take(3))
          RecentTransaction(
            customerId: entry.customer.id,
            customerName: entry.customer.name,
            type: entry.transaction.type,
            amount: entry.transaction.amount,
          ),
      ];
      if (!mounted) return;
      setState(() {
        _todaySales = Shekel.format(sales);
        _homeRecent
          ..clear()
          ..addAll(recent);
      });
    } catch (_) {
      if (!mounted) return;
      // عند الفشل لا نعرض صفرًا لأن المبيعات غير معروفة
      setState(() {
        _todaySales = null;
        _homeRecent.clear();
      });
    }
  }

  // العملاء غير المؤرشفين
  Iterable<CustomerModel> get _activeCustomers =>
      _customers.where((customer) => !customer.isArchived);

  // فتح شاشة إضافة عميل
  Future<CustomerModel?> _addCustomer({
    bool showCustomers = true,
    String? name,
  }) async {
    FocusScope.of(context).unfocus();
    if (!FatoraRepository.supported) {
      showErrorSnackBar(context, 'حفظ العملاء متاح على أندرويد فقط');
      return null;
    }
    final customer = await Navigator.push<CustomerModel>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AddCustomerScreen(repository: _repository, initialName: name),
      ),
    );
    if (!mounted || customer == null) return null;

    setState(() {
      if (showCustomers) _currentIndex = 1;
    });
    _showSuccess('تمت إضافة العميل');
    return customer;
  }

  // فتح شاشة تعديل العميل
  Future<void> _editCustomer(CustomerModel customer) async {
    final index = _customers.indexOf(customer);
    if (index == -1 || customer.isArchived) return;
    final updated = await Navigator.push<CustomerModel>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            EditCustomerScreen(customer: customer, repository: _repository),
      ),
    );
    if (!mounted || updated == null || updated == customer) return;
    await _refreshHomeData();
    if (!mounted) return;
    _showSuccess('تم تعديل بيانات العميل');
  }

  // رسالة النجاح أسفل الشاشة
  void _showSuccess(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          margin: EdgeInsets.fromLTRB(
            30,
            0,
            30,
            _currentIndex == 1 && _activeCustomers.isNotEmpty
                ? CustomersScreen.addButtonSpace
                : 18,
          ),
          content: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_rounded, color: Colors.white),
              const Gap(14),
              Flexible(child: CustomText(text: message)),
            ],
          ),
        ),
      );
  }

  // تسجيل معاملة بالصوت
  Future<void> _openVoiceScreen() async {
    final transcript = await VoiceTransactionScreen.show(context);
    if (!mounted || transcript == null) return;

    // اختار المستخدم التسجيل اليدوي
    if (transcript.isEmpty) {
      await _openTransactionScreen();
      return;
    }

    // تحليل الكلام لاستخراج العميل والمبلغ والنوع
    final result = await VoiceParseDialog.show(
      context,
      VoiceParser.parse(transcript),
    );
    if (!mounted) return;
    // البحث عن العميل بالاسم الذي ذُكر في التسجيل
    final spokenName = result?.customerName ?? '';
    final name = NameFormatter.normalize(spokenName);
    final same = <CustomerModel>[];
    final close = <CustomerModel>[];
    final similar = <CustomerModel>[];
    for (final item in _activeCustomers) {
      final itemName = NameFormatter.normalize(item.name);
      if (itemName == name) {
        same.add(item);
      } else if (NameFormatter.includes(itemName, name)) {
        // «أحمد» قريب من «أحمد علي» و«أبو أحمد»
        close.add(item);
      } else if (NameFormatter.isSimilar(itemName, name)) {
        similar.add(item);
      }
    }
    // إذا لم يُسجَّل الاسم نفسه نعرض الأسماء المشابهة أيضًا
    if (same.isEmpty) close.addAll(similar);
    // إذا وُجد أكثر من اسم متشابه يختار المستخدم بينهم
    var customer = same.firstOrNull;
    if (same.length > 1 || close.isNotEmpty) {
      customer = await CustomerMatchDialog.show(context, spokenName, [
        ...same,
        ...close,
      ]);
      if (!mounted) return;
    }
    final unknownName = customer == null ? result?.customerName : null;
    // إذا لم يُعرف العميل نضع الكلام كاملًا في الوصف
    final product = customer == null && unknownName == null
        ? null
        : result?.product;
    await _openTransactionScreen(
      customer: customer,
      canChangeCustomer: true,
      newCustomerName: unknownName,
      type: result?.type,
      initialAmount: result?.amount ?? '',
      initialDescription: product ?? transcript,
      notice: [
        if (result != null && result.message.isNotEmpty) result.message,
        if (unknownName != null) 'اسم العميل في التسجيل: $unknownName',
      ].join('\n'),
    );
  }

  // فتح شاشة تسجيل معاملة
  Future<void> _openTransactionScreen({
    CustomerModel? customer,
    bool canChangeCustomer = false,
    String? newCustomerName,
    TransactionType? type = TransactionType.debt,
    String initialAmount = '',
    String initialDescription = '',
    String notice = '',
  }) async {
    final confirmed = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => RecordTransactionScreen(
          repository: _repository,
          customers: _activeCustomers,
          initialCustomer: customer,
          canChangeCustomer: canChangeCustomer,
          initialType: type,
          initialAmount: initialAmount,
          initialDescription: initialDescription,
          notice: notice,
          onAddCustomer: () =>
              _addCustomer(showCustomers: false, name: newCustomerName),
        ),
      ),
    );
    if (!mounted || confirmed != true) return;
    await _refreshHomeData();
    if (!mounted) return;
    _showSuccess('تم حفظ المعاملة');
  }

  // تحميل كل المعاملات
  Future<List<TransactionEntry>> _loadAllTransactions() async {
    if (!FatoraRepository.supported) return [];
    return _repository.loadAllTransactions();
  }

  // فتح شاشة تعديل المعاملة
  Future<bool> _editTransaction(TransactionEntry entry) async {
    if (entry.customer.isArchived) return false;
    final result = await Navigator.push<TransactionEditResult>(
      context,
      MaterialPageRoute(
        builder: (_) => EditTransactionScreen(
          customer: entry.customer,
          transaction: entry.transaction,
          repository: _repository,
        ),
      ),
    );
    if (!mounted || result == null) return false;
    setState(() {});
    await _refreshHomeData();
    if (!mounted) return false;
    _showSuccess(
      result == TransactionEditResult.deleted
          ? 'تم حذف المعاملة'
          : 'تم تعديل المعاملة',
    );
    return true;
  }

  // فتح شاشة كل المعاملات
  Future<void> _openAllTransactions() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => AllTransactionsScreen(
          loadTransactions: _loadAllTransactions,
          onEdit: _editTransaction,
        ),
      ),
    );
  }

  // فتح شاشة كشف المبيعات
  Future<void> _openSalesReport() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            SalesReportScreen(loadTransactions: _loadAllTransactions),
      ),
    );
  }

  // فتح شاشة النسخ الاحتياطي
  Future<void> _openBackupScreen() async {
    final restored = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => BackupScreen(repository: _repository)),
    );
    if (!mounted || restored != true) return;
    setState(() => _restoreCount++);
    await _refreshHomeData();
    if (!mounted) return;
    _showSuccess('تم استيراد النسخة الاحتياطية');
  }

  // فتح شاشة بيانات المتجر
  Future<void> _editStoreProfile() async {
    final name = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => StoreProfileScreen(initialName: _storeName),
      ),
    );
    if (!mounted || name == null) return;
    setState(() => _storeName = name);
  }

  // تغيير مظهر التطبيق
  void _changeThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
    widget.onThemeModeChanged(mode);
  }

  // حذف كل البيانات بعد التأكيد
  Future<void> _deleteAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.delete_forever_outlined),
        title: const CustomText(text: 'حذف كل البيانات؟'),
        content: const CustomText(
          text: 'سيتم حذف العملاء والمعاملات واسم المتجر من هذا الجهاز. لا يمكن التراجع عن هذا الإجراء.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const CustomText(text: 'إلغاء'),
          ),
          CustomButton(
            text: 'حذف كل البيانات',
            color: Theme.of(context).colorScheme.error,
            onTap: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _busy = true);
    try {
      if (FatoraRepository.supported) await _repository.deleteAllData();
      await _storeProfile.clearStoreName();
      await ThemePreferenceRepository().save(ThemeMode.system);
      if (!mounted) return;
      setState(() {
        _storeName = '';
        _todaySales = '0';
        _themeMode = ThemeMode.system;
        _homeRecent.clear();
        _currentIndex = 0;
      });
      widget.onThemeModeChanged(ThemeMode.system);
    } catch (_) {
      if (mounted) {
        showErrorSnackBar(context, 'تعذّر حذف البيانات، حاول مرة أخرى');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // فتح أرشيف العملاء
  Future<void> _openArchiveScreen() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => ArchivedCustomersScreen(
          customers: _customers.where((item) => item.isArchived).toList(),
          onCustomerTap: _openCustomerDetails,
          onRestore: _restoreCustomer,
        ),
      ),
    );
  }

  // فتح تفاصيل العميل
  Future<bool> _openCustomerDetails(CustomerModel customer) async {
    FocusScope.of(context).unfocus();
    // تحميل السجل يستبدل كائن العميل، لذلك نبحث بالمعرّف
    final index = customer.id == null
        ? _customers.indexOf(customer)
        : _customers.indexWhere((item) => item.id == customer.id);
    if (_busy || index == -1) return false;
    setState(() => _busy = true);
    try {
      await _repository.loadHistory(customer);
    } catch (_) {
      if (mounted) {
        showErrorSnackBar(context, 'تعذّر تحميل سجل العميل، حاول مرة أخرى');
      }
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return false;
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
              onRecordTransaction: (type) async {
                await _openTransactionScreen(customer: current, type: type);
                if (context.mounted) refreshDetails(() {});
              },
            );
          },
        ),
      ),
    );
    if (!mounted || confirmed != true) return false;
    return _changeArchiveState(_customers[index], !customer.isArchived);
  }

  // استعادة عميل من الأرشيف
  Future<bool> _restoreCustomer(CustomerModel customer) async {
    final confirmed = await RestoreCustomerDialog.show(context, customer.name);
    if (!mounted || confirmed != true) return false;
    return _changeArchiveState(customer, false);
  }

  // أرشفة العميل أو استعادته
  Future<bool> _changeArchiveState(
    CustomerModel customer,
    bool archived,
  ) async {
    if (_busy) return false;
    setState(() => _busy = true);
    try {
      await _repository.setArchived(customer, archived);
    } catch (_) {
      if (mounted) {
        showErrorSnackBar(
          context,
          archived
              ? 'تعذّرت الأرشفة، تأكد أن الرصيد صفر'
              : 'تعذّرت استعادة العميل',
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return false;
    setState(() => _currentIndex = 1);
    _showSuccess(archived ? 'تمت أرشفة العميل' : 'تمت استعادة العميل بنجاح');
    return true;
  }

  // التنقل بين الصفحات
  void _selectTab(int index) {
    if (_currentIndex == index) return;
    FocusScope.of(context).unfocus();
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    // رسالة تعذّر تحميل البيانات
    if (_loadFailed) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CustomText(
                text: 'تعذّر تحميل البيانات المحفوظة على الجهاز',
              ),
              const Gap(16),
              CustomButton(
                text: 'إعادة المحاولة',
                onTap: () {
                  setState(() => _loading = true);
                  _load();
                },
              ),
            ],
          ),
        ),
      );
    }
    // أول استخدام: طلب اسم المتجر
    if (_storeName.isEmpty) {
      return StoreProfileScreen(
        initialName: null,
        firstLaunch: true,
        onFirstNameSaved: (name) => setState(() => _storeName = name),
      );
    }
    final activeCustomers = _activeCustomers.toList();

    return PopScope<void>(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _currentIndex != 0) _selectTab(0);
      },
      child: AbsorbPointer(
        absorbing: _busy,
        child: Scaffold(
          // الشريط العلوي: شعار المتجر واسمه
          appBar: AppBar(
            toolbarHeight: AppSpacing.appBarHeight,
            titleSpacing: AppSpacing.pageHorizontal,
            title: _currentIndex == 0
                ? Row(
                    children: [
                      CircleAvatar(
                        radius: 21,
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .primaryContainer,
                        child: CustomText(
                          text: NameFormatter.initials(_storeName),
                          style: AppTextStyles.sectionTitle,
                          color: Theme.of(context)
                              .colorScheme
                              .onPrimaryContainer,
                        ),
                      ),
                      const Gap(12),
                      Expanded(
                        child: CustomText(
                          text: _storeName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  )
                : CustomText(
                    text: _currentIndex == 1 ? 'العملاء' : 'الإعدادات',
                  ),
            actions: [
              if (_currentIndex == 0) ...[
                // زر إضافة عميل
                IconButton(
                  tooltip: 'إضافة عميل',
                  onPressed: _addCustomer,
                  icon: const Icon(Icons.person_add_alt_1_outlined),
                ),
                const Gap(12),
              ],
            ],
          ),
          body: IndexedStack(
            index: _currentIndex,
            sizing: StackFit.expand,
            children: [
              // الشاشة الرئيسية
              HomeScreen(
                totalDebt: _repository.totalDebt,
                todaySales: _todaySales,
                recentTransactions: _homeRecent,
                onRetry: _refreshHomeData,
                onVoiceTap: _openVoiceScreen,
                onManualTap: _openTransactionScreen,
              ),
              // شاشة العملاء
              CustomersScreen(
                key: ValueKey('$_restoreCount-${activeCustomers.length}'),
                customers: activeCustomers,
                onCustomerTap: _openCustomerDetails,
                onAddCustomer: _addCustomer,
              ),
              // شاشة الإعدادات
              SettingsScreen(
                storeName: _storeName,
                onProfileTap: _editStoreProfile,
                onBackupTap: _openBackupScreen,
                onCustomersTap: () => _selectTab(1),
                onArchiveTap: _openArchiveScreen,
                onTransactionsTap: _openAllTransactions,
                onSalesReportTap: _openSalesReport,
                onDeleteAllTap: _deleteAllData,
                themeMode: _themeMode,
                onThemeModeChanged: _changeThemeMode,
              ),
            ],
          ),
          // شريط التنقل السفلي
          bottomNavigationBar: AppBottomNavigationBar(
            currentIndex: _currentIndex,
            onTabSelected: _selectTab,
          ),
        ),
      ),
    );
  }
}
