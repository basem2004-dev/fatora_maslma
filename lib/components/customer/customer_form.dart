import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/customer_model.dart';
import 'customer_form_field.dart';

class CustomerForm extends StatefulWidget {
  const CustomerForm({super.key, this.customer, required this.onSubmit});

  final CustomerModel? customer;
  final void Function(String name, String? phone) onSubmit;

  @override
  State<CustomerForm> createState() => _CustomerFormState();
}

class _CustomerFormState extends State<CustomerForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.customer?.name);
    _phoneController = TextEditingController(text: widget.customer?.phone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) return null;

    // نتجاهل فواصل التنسيق عند فحص طول الرقم.
    final number = phone.replaceAll(RegExp(r'[\s()-]'), '');
    if (!RegExp(r'^\+?[0-9٠-٩۰-۹]+$').hasMatch(number)) {
      return 'رقم الهاتف غير صحيح';
    }
    final digits = number.replaceFirst('+', '');
    final localMobile = RegExp(r'^[0٠۰][5٥۵]').hasMatch(digits);
    if (digits.length < (localMobile ? 10 : 7)) {
      return 'رقم الهاتف غير مكتمل';
    }
    if (digits.length > (localMobile ? 10 : 15)) {
      return 'رقم الهاتف غير صحيح';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final phone = _phoneController.text.trim();
    widget.onSubmit(_nameController.text.trim(), phone.isEmpty ? null : phone);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final editing = widget.customer != null;
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;

    return SafeArea(
      child: Form(
        key: _formKey,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            // يبقى الزر بالأسفل، ويمكن التمرير عند فتح لوحة المفاتيح.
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
                          builder: (_context, value, _child) {
                            final name = value.text.trim();
                            return CircleAvatar(
                              radius: 44,
                              backgroundColor: isDark
                                  ? AppColors.darkPrimaryContainer
                                  : AppColors.primary,
                              foregroundColor: AppColors.white,
                              child: name.isEmpty
                                  ? const Icon(Icons.person_outline_rounded)
                                  : Text(
                                      name.characters.first,
                                      style: AppTextStyles.screenTitle,
                                    ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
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
                    const SizedBox(height: 12),
                    CustomerFormField(
                      label: 'رقم الهاتف (اختياري)',
                      editing: editing,
                      hint: 'اكتب رقم الهاتف',
                      controller: _phoneController,
                      isPhone: true,
                      validator: _validatePhone,
                      onSubmitted: (_) => _submit(),
                    ),
                    SizedBox(height: editing ? 48 : 38),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        editing
                            ? 'تظهر التعديلات في المعاينة فقط\nوتختفي عند إعادة تشغيل التطبيق'
                            : 'الاسم هو الحقل الوحيد المطلوب\nستظهر البطاقة في المعاينة فقط',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.fieldLabel.copyWith(
                          height: 2,
                          color: isDark
                              ? AppColors.darkHelperText
                              : AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    const Spacer(),
                    FilledButton(
                      onPressed: _submit,
                      child: Text(editing ? 'تطبيق التعديلات' : 'إضافة العميل'),
                    ),
                    if (editing) ...[
                      const SizedBox(height: 18),
                      OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: theme.colorScheme.surface,
                          side: BorderSide(
                            color: theme.colorScheme.outline,
                            width: 0.5,
                          ),
                        ),
                        child: const Text('إلغاء'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
