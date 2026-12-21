import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

import '../../components/customer/customer_picker_sheet.dart';
import '../../components/transaction/transaction_amount_field.dart';
import '../../components/transaction/transaction_balance_preview.dart';
import '../../components/transaction/transaction_confirmation_dialog.dart';
import '../../components/transaction/transaction_customer_field.dart';
import '../../components/transaction/transaction_description_field.dart';
import '../../components/transaction/transaction_field_error.dart';
import '../../components/transaction/transaction_type_selector.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/customer_model.dart';
import '../../models/transaction_type.dart';
import '../../models/voice_transaction.dart';
import 'voice_transaction_screen.dart';

class RecordTransactionScreen extends StatefulWidget {
  const RecordTransactionScreen({
    super.key,
    required this.customers,
    required this.onAddCustomer,
    this.initialCustomer,
    this.initialType = TransactionType.debt,
  });

  final Iterable<CustomerModel> customers;
  final Future<CustomerModel?> Function() onAddCustomer;
  final CustomerModel? initialCustomer;
  final TransactionType initialType;

  @override
  State<RecordTransactionScreen> createState() =>
      _RecordTransactionScreenState();
}

class _RecordTransactionScreenState extends State<RecordTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customerKey = GlobalKey<FormFieldState<CustomerModel>>();
  final _amountKey = GlobalKey<FormFieldState<String>>();
  late CustomerModel? _selectedCustomer = widget.initialCustomer;
  late TransactionType _selectedType = widget.initialType;
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _reviewing = false;

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectCustomer(FormFieldState<CustomerModel> field) async {
    FocusScope.of(context).unfocus();
    final theme = Theme.of(context);
    final customer = widget.customers.isEmpty
        ? await widget.onAddCustomer()
        : await showModalBottomSheet<CustomerModel>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            clipBehavior: Clip.antiAlias,
            backgroundColor: theme.brightness == Brightness.dark
                ? theme.scaffoldBackgroundColor
                : theme.colorScheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(48),
              ),
              side: BorderSide(color: theme.colorScheme.outline, width: 0.5),
            ),
            builder: (_) =>
                CustomerPickerSheet(customers: widget.customers.toList()),
          );

    // إغلاق القائمة من دون اختيار يحافظ على العميل السابق.
    if (!mounted || !field.mounted || customer == null) return;
    field.didChange(customer);
    setState(() => _selectedCustomer = customer);
  }

  Future<void> _previewVoice() async {
    if (_reviewing) return;
    FocusScope.of(context).unfocus();
    if (widget.customers.isEmpty) {
      final field = _customerKey.currentState;
      if (field == null) return;
      await _selectCustomer(field);
      if (!mounted || _selectedCustomer == null) return;
    }

    final result = await Navigator.push<VoiceResult>(
      context,
      MaterialPageRoute(
        builder: (_) => VoiceTransactionScreen(
          customer: _selectedCustomer ?? widget.customers.first,
          description: _descriptionController.text.trim(),
        ),
      ),
    );
    if (!mounted || result == null) return;
    if (result.confirmed) {
      Navigator.pop(context, true);
      return;
    }

    final draft = result.draft;
    final amount = draft.amount;
    setState(() {
      _selectedCustomer = draft.customer;
      _selectedType = draft.type;
      _amountController.text = amount;
    });
    _customerKey.currentState?.didChange(draft.customer);
    _amountKey.currentState?.didChange(amount);
  }

  String? _validateAmount(String? text) {
    final amount = text ?? '';
    if (!RegExp(r'[1-9١-٩۱-۹]').hasMatch(amount) ||
        RegExp(r'[.,٫،]$').hasMatch(amount)) {
      return 'الرجاء إدخال مبلغ صحيح أكبر من صفر';
    }
    return null;
  }

  Future<void> _continue() async {
    if (_reviewing) return;
    FocusScope.of(context).unfocus();
    final errors = _formKey.currentState!.validateGranularly();
    if (errors.isNotEmpty) {
      // نُظهر أول حقل يحتاج إلى تصحيح حتى لو كان خارج الشاشة.
      final first = errors.first;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (first.mounted) {
          Scrollable.ensureVisible(
            first.context,
            duration: const Duration(milliseconds: 250),
          );
        }
      });
      return;
    }

    _reviewing = true;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => TransactionConfirmationDialog(
        customerName: _selectedCustomer!.name,
        type: _selectedType,
        amount: _amountController.text.trim(),
        description: _descriptionController.text.trim(),
      ),
    );
    if (!mounted) return;
    _reviewing = false;
    if (confirmed == true) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تسجيل معاملة'),
        toolbarHeight: AppSpacing.appBarHeight,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        actions: [
          IconButton(
            tooltip: 'معاينة التسجيل بالصوت',
            icon: const Icon(Icons.mic_none_rounded),
            onPressed: _previewVoice,
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageHorizontal,
              vertical: 36,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('العميل', style: AppTextStyles.fieldLabel),
                const SizedBox(height: 10),
                FormField<CustomerModel>(
                  key: _customerKey,
                  initialValue: widget.initialCustomer,
                  autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                  validator: (customer) =>
                      customer == null ? 'الرجاء اختيار العميل' : null,
                  builder: (field) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.customers.isEmpty && field.value == null)
                        FilledButton.icon(
                          onPressed: () => _selectCustomer(field),
                          icon: const Icon(Icons.person_add_alt_1_outlined),
                          label: const Text('إضافة أول عميل'),
                        )
                      else
                        TransactionCustomerField(
                          customer: field.value,
                          // عند الدخول من التفاصيل تبقى المعاملة لنفس العميل.
                          onTap: widget.initialCustomer == null
                              ? () => _selectCustomer(field)
                              : null,
                        ),
                      if (field.hasError)
                        TransactionFieldError(message: field.errorText!),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                TransactionTypeSelector(
                  selectedType: _selectedType,
                  onChanged: (type) => setState(() => _selectedType = type),
                ),
                const SizedBox(height: 12),
                FormField<String>(
                  key: _amountKey,
                  initialValue: _amountController.text,
                  validator: _validateAmount,
                  autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                  builder: (field) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TransactionAmountField(
                        controller: _amountController,
                        onChanged: field.didChange,
                      ),
                      if (field.hasError)
                        TransactionFieldError(message: field.errorText!),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                TransactionDescriptionField(
                  controller: _descriptionController,
                  type: _selectedType,
                ),
                const SizedBox(height: 16),
                if (_selectedCustomer != null)
                  TransactionBalancePreview(
                    type: _selectedType,
                    amountController: _amountController,
                  ),
                const SizedBox(height: 40),
                FilledButton(
                  onPressed: _continue,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, AppSpacing.controlHeight),
                  ),
                  child: const Text('متابعة'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
