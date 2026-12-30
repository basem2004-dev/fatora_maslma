import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../components/common/custom_button.dart';
import '../../components/common/feedback_snack_bar.dart';
import '../../components/customer/customer_picker_sheet.dart';
import '../../components/transaction/transaction_amount_field.dart';
import '../../components/transaction/transaction_balance_preview.dart';
import '../../components/transaction/transaction_confirmation_dialog.dart';
import '../../components/transaction/transaction_customer_field.dart';
import '../../components/transaction/transaction_description_field.dart';
import '../../components/transaction/transaction_field_error.dart';
import '../../components/transaction/transaction_type_selector.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/shekel.dart';
import '../../models/customer_model.dart';
import '../../models/transaction_type.dart';
import '../../repositories/fatora_repository.dart';
import 'voice_transaction_screen.dart';
import '../../components/common/custom_text.dart';

// شاشة تسجيل معاملة
class RecordTransactionScreen extends StatefulWidget {
  const RecordTransactionScreen({
    super.key,
    required this.customers,
    required this.onAddCustomer,
    required this.repository,
    this.initialCustomer,
    this.canChangeCustomer = false,
    this.initialType = TransactionType.debt,
    this.initialAmount = '',
    this.initialDescription = '',
    this.notice = '',
  });

  final Iterable<CustomerModel> customers;
  final FatoraRepository repository;
  final Future<CustomerModel?> Function() onAddCustomer;
  final CustomerModel? initialCustomer;
  final bool canChangeCustomer;
  final TransactionType? initialType;
  final String initialAmount;
  final String initialDescription;
  final String notice;

  @override
  State<RecordTransactionScreen> createState() =>
      _RecordTransactionScreenState();
}

class _RecordTransactionScreenState extends State<RecordTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;
  final _customerKey = GlobalKey<FormFieldState<CustomerModel>>();
  CustomerModel? _selectedCustomer;
  TransactionType? _selectedType;
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedCustomer = widget.initialCustomer;
    _selectedType = widget.initialType;
    _amountController.text = widget.initialAmount;
    _descriptionController.text = widget.initialDescription;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // إملاء الوصف بالصوت
  Future<void> _dictateDescription() async {
    final words = await VoiceTransactionScreen.show(
      context,
      descriptionOnly: true,
    );
    if (!mounted || words == null || words.isEmpty) return;

    final current = _descriptionController.text.trimRight();
    final text = current.isEmpty ? words : '$current $words';
    _descriptionController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  // اختيار العميل من القائمة
  Future<void> _selectCustomer() async {
    FocusScope.of(context).unfocus();
    final theme = Theme.of(context);
    final CustomerModel? customer;
    if (widget.customers.isEmpty) {
      customer = await widget.onAddCustomer();
    } else {
      customer = await showModalBottomSheet<CustomerModel>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        clipBehavior: Clip.antiAlias,
        backgroundColor: theme.brightness == Brightness.dark
            ? theme.scaffoldBackgroundColor
            : theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(48)),
          side: BorderSide(color: theme.colorScheme.outline, width: 0.5),
        ),
        builder: (_) => CustomerPickerSheet(
          customers: widget.customers.toList(),
          onAddCustomer: widget.onAddCustomer,
        ),
      );
    }

    if (!mounted || customer == null) return;
    _customerKey.currentState?.didChange(customer);
    setState(() => _selectedCustomer = customer);
  }

  // التأكد من صحة المبلغ
  String? _validateAmount(String? text) {
    final amount = text ?? '';
    if ((Shekel.parse(amount) ?? 0) <= 0) {
      return 'الرجاء إدخال مبلغ صحيح أكبر من صفر';
    }
    final customer = _selectedCustomer;
    final type = _selectedType;
    if (customer == null || type == null) return null;

    final balance = Shekel.preview(customer.balanceAgorot, type, amount);
    if (balance == null) return 'المبلغ أكبر من الحد المسموح';
    return null;
  }

  // التأكد من الخانات والانتقال إلى أول خطأ
  bool _validateForm() {
    final errors = _formKey.currentState!.validateGranularly();
    if (errors.isEmpty) return true;

    final firstError = errors.first;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!firstError.mounted) return;
      Scrollable.ensureVisible(
        firstError.context,
        duration: const Duration(milliseconds: 250),
      );
    });
    return false;
  }

  // مراجعة المعاملة ثم حفظها
  Future<void> _continue() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    if (!_validateForm()) return;

    final customer = _selectedCustomer!;
    final type = _selectedType!;
    final amount = _amountController.text.trim();
    final description = _descriptionController.text.trim();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => TransactionConfirmationDialog(
        customerName: customer.name,
        type: type,
        amount: Shekel.format(Shekel.parse(amount)!),
        description: description,
        balanceAfter: Shekel.preview(customer.balanceAgorot, type, amount),
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _saving = true);
    try {
      await widget.repository.addTransaction(
        customer,
        type,
        amount,
        description,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      showErrorSnackBar(
        context,
        'تعذّر حفظ المعاملة، حاول مرة أخرى',
        error: error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PopScope(
      canPop: !_saving,
      child: AbsorbPointer(
        absorbing: _saving,
        child: Scaffold(
          appBar: AppBar(
            title: const CustomText(text: 'تسجيل معاملة'),
            toolbarHeight: AppSpacing.appBarHeight,
            leading: BackButton(onPressed: () => Navigator.pop(context)),
            actions: [
              // زر الميكروفون لإملاء الوصف
              IconButton(
                tooltip: 'إملاء وصف المعاملة',
                icon: const Icon(Icons.mic_none_rounded),
                onPressed: _dictateDescription,
              ),
              const Gap(12),
            ],
          ),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageHorizontal,
                  vertical: 36,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ملاحظة تظهر بعد التسجيل بالصوت
                    if (widget.notice.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: colors.secondaryContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: CustomText(
                          text: widget.notice,
                          color: colors.onSecondaryContainer,
                        ),
                      ),
                      const Gap(18),
                    ],
                    const CustomText(
                      text: 'العميل',
                      style: AppTextStyles.fieldLabel,
                    ),
                    const Gap(10),
                    // اختيار العميل
                    FormField<CustomerModel>(
                      key: _customerKey,
                      initialValue: widget.initialCustomer,
                      autovalidateMode:
                          AutovalidateMode.onUserInteractionIfError,
                      validator: (customer) =>
                          customer == null ? 'الرجاء اختيار العميل' : null,
                      builder: (field) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (widget.customers.isEmpty && field.value == null)
                            CustomButton(
                              text: 'إضافة أول عميل',
                              onTap: _selectCustomer,
                              icon: Icons.person_add_alt_1_outlined,
                            )
                          else
                            TransactionCustomerField(
                              customer: field.value,
                              onTap:
                                  widget.initialCustomer == null ||
                                      widget.canChangeCustomer
                                  ? _selectCustomer
                                  : null,
                            ),
                          if (field.hasError)
                            TransactionFieldError(message: field.errorText!),
                        ],
                      ),
                    ),
                    const Gap(20),
                    // اختيار نوع المعاملة
                    FormField<TransactionType>(
                      initialValue: widget.initialType,
                      autovalidateMode:
                          AutovalidateMode.onUserInteractionIfError,
                      validator: (type) =>
                          type == null ? 'الرجاء اختيار نوع المعاملة' : null,
                      builder: (field) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TransactionTypeSelector(
                            selectedType: field.value,
                            onChanged: (type) {
                              field.didChange(type);
                              setState(() => _selectedType = type);
                            },
                          ),
                          if (field.hasError)
                            TransactionFieldError(message: field.errorText!),
                        ],
                      ),
                    ),
                    const Gap(12),
                    // خانة المبلغ
                    FormField<String>(
                      initialValue: _amountController.text,
                      validator: _validateAmount,
                      autovalidateMode:
                          AutovalidateMode.onUserInteractionIfError,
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
                    const Gap(18),
                    // خانة الوصف
                    TransactionDescriptionField(
                      controller: _descriptionController,
                      type: _selectedType,
                    ),
                    const Gap(16),
                    // الرصيد بعد العملية
                    if (_selectedCustomer != null && _selectedType != null)
                      TransactionBalancePreview(
                        type: _selectedType!,
                        balanceAgorot: _selectedCustomer!.balanceAgorot,
                        amountController: _amountController,
                      ),
                    const Gap(40),
                    // زر المتابعة
                    CustomButton(
                      text: _saving ? 'جارٍ الحفظ…' : 'متابعة',
                      onTap: _saving ? null : _continue,
                      height: AppSpacing.controlHeight,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
