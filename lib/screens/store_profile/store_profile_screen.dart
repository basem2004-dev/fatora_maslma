import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../components/common/custom_button.dart';
import '../../components/common/custom_text.dart';
import '../../components/common/custom_text_field.dart';
import '../../components/common/feedback_snack_bar.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../repositories/store_profile_repository.dart';

// شاشة بيانات المتجر، وتظهر أيضًا عند أول استخدام
class StoreProfileScreen extends StatefulWidget {
  const StoreProfileScreen({
    super.key,
    required this.initialName,
    this.firstLaunch = false,
    this.onFirstNameSaved,
  });

  final String? initialName;
  final bool firstLaunch;
  final ValueChanged<String>? onFirstNameSaved;

  @override
  State<StoreProfileScreen> createState() => _StoreProfileScreenState();
}

class _StoreProfileScreenState extends State<StoreProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _profile = StoreProfileRepository();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.initialName ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // حفظ اسم المتجر
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final name = _nameController.text.trim();
    try {
      await _profile.saveStoreName(name);
      if (!mounted) return;
      if (widget.firstLaunch) {
        widget.onFirstNameSaved?.call(name);
      } else {
        Navigator.pop(context, name);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      showErrorSnackBar(context, 'تعذّر حفظ اسم المتجر، حاول مرة أخرى');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      canPop: !widget.firstLaunch && !_saving,
      child: Scaffold(
        appBar: widget.firstLaunch
            ? null
            : AppBar(
                title: const CustomText(text: 'بيانات المتجر'),
                toolbarHeight: AppSpacing.appBarHeight,
              ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.storefront_outlined,
                      size: 56,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const Gap(22),
                    CustomText(
                      text: widget.firstLaunch ? 'شو اسم متجرك؟' : 'اسم المتجر',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.screenTitle,
                    ),
                    const Gap(10),
                    CustomText(
                      text: widget.firstLaunch
                          ? 'اكتب الاسم ليظهر في الصفحة الرئيسية.'
                          : 'عدّل الاسم الظاهر أعلى الصفحة الرئيسية.',
                      textAlign: TextAlign.center,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const Gap(28),
                    // خانة اسم المتجر
                    CustomTextField(
                      controller: _nameController,
                      autofocus: widget.firstLaunch,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _save(),
                      label: 'اسم المتجر',
                      hint: 'اكتب اسم المتجر',
                      prefixIcon: const Icon(Icons.store_outlined),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'اكتب اسم المتجر للمتابعة'
                          : null,
                    ),
                    const Gap(24),
                    // زر الحفظ
                    CustomButton(
                      text: _saving
                          ? 'جارٍ الحفظ…'
                          : widget.firstLaunch
                          ? 'ابدأ الاستخدام'
                          : 'حفظ التعديل',
                      onTap: _saving ? null : _save,
                      textStyle: AppTextStyles.sectionTitle,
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
