import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/customer_model.dart';
import '../common/custom_button.dart';
import '../common/feedback_snack_bar.dart';
import 'customer_form_field.dart';
import '../common/custom_text.dart';

// نموذج إضافة العميل وتعديله
class CustomerForm extends StatefulWidget {
  const CustomerForm({
    super.key,
    this.customer,
    this.initialName,
    required this.onSubmit,
  });

  final CustomerModel? customer;
  final String? initialName;
  final Future<CustomerModel> Function(String name, String? phone) onSubmit;

  @override
  State<CustomerForm> createState() => _CustomerFormState();
}

class _CustomerFormState extends State<CustomerForm> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.customer?.name ?? widget.initialName,
    );
    _phoneController = TextEditingController(text: widget.customer?.phone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String get _formHint {
    if (widget.customer != null) {
      return 'سيُحفظ التعديل على هذا الجهاز\nويبقى الرصيد وسجل المعاملات كما هما';
    }
    return 'الاسم هو الحقل الوحيد المطلوب\nيمكنك إضافة رقم الهاتف لاحقًا';
  }

  // التأكد من صحة رقم الهاتف
  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) return null;

    final number = phone.replaceAll(RegExp(r'[\s()-]'), '');
    if (!RegExp(r'^\+?[0-9٠-٩۰-۹]+$').hasMatch(number)) {
      return 'رقم الهاتف غير صحيح';
    }
    final digits = number.replaceFirst('+', '');
    // رقم الجوال الذي يبدأ بـ 05 يتكون من 10 أرقام
    final localMobile = RegExp(r'^[0٠۰][5٥۵]').hasMatch(digits);
    if (digits.length < (localMobile ? 10 : 7)) {
      return 'رقم الهاتف غير مكتمل';
    }
    if (digits.length > (localMobile ? 10 : 15)) {
      return 'رقم الهاتف غير صحيح';
    }
    return null;
  }

  // حفظ بيانات العميل
  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;

    final phone = _phoneController.text.trim();
    setState(() => _saving = true);
    try {
      final customer = await widget.onSubmit(
        _nameController.text.trim(),
        phone.isEmpty ? null : phone,
      );
      if (mounted) Navigator.pop(context, customer);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      showErrorSnackBar(context, 'تعذّر حفظ العميل، حاول مرة أخرى');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final editing = widget.customer != null;
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;

    return PopScope(
      canPop: !_saving,
      child: AbsorbPointer(
        absorbing: _saving,
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.pageHorizontal,
                      40,
                      AppSpacing.pageHorizontal,
                      keyboardVisible ? 16 : (editing ? 42 : 112),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (editing) ...[
                          Center(
                            child: ValueListenableBuilder<TextEditingValue>(
                              valueListenable: _nameController,
                              builder: (context, value, child) {
                                final name = value.text.trim();
                                return CircleAvatar(
                                  radius: 44,
                                  backgroundColor: isDark
                                      ? AppColors.darkPrimaryContainer
                                      : AppColors.primary,
                                  foregroundColor: AppColors.white,
                                  child: name.isEmpty
                                      ? const Icon(Icons.person_outline_rounded)
                                      : CustomText(
                                          text: name.characters.first,
                                          style: AppTextStyles.screenTitle,
                                        ),
                                );
                              },
                            ),
                          ),
                          const Gap(40),
                        ],
                        // خانة اسم العميل
                        CustomerFormField(
                          label: 'اسم العميل',
                          editing: editing,
                          controller: _nameController,
                          isRequired: true,
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'الرجاء إدخال اسم العميل'
                              : null,
                        ),
                        const Gap(12),
                        // خانة رقم الهاتف
                        CustomerFormField(
                          label: 'رقم الهاتف (اختياري)',
                          editing: editing,
                          hint: 'اكتب رقم الهاتف',
                          controller: _phoneController,
                          isPhone: true,
                          validator: _validatePhone,
                          onSubmitted: (_) => _submit(),
                        ),
                        Gap(editing ? 48 : 38),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: CustomText(
                            text: _formHint,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.fieldLabel.copyWith(
                              height: 2,
                              color: isDark
                                  ? AppColors.darkHelperText
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                        const Gap(32),
                        const Spacer(),
                        // زر الحفظ
                        CustomButton(
                          text: _saving
                              ? 'جارٍ الحفظ…'
                              : editing
                              ? 'تطبيق التعديلات'
                              : 'إضافة العميل',
                          onTap: _saving ? null : _submit,
                        ),
                        if (editing) ...[
                          const Gap(18),
                          // زر الإلغاء
                          CustomButton(
                            text: 'إلغاء',
                            color: theme.colorScheme.surface,
                            outlined: true,
                            side: BorderSide(
                              color: theme.colorScheme.outline,
                              width: 0.5,
                            ),
                            onTap: () => Navigator.pop(context),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
