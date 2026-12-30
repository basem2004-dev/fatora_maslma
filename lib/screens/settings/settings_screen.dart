import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/name_formatter.dart';
import '../../components/common/custom_text.dart';

// شاشة الإعدادات
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.storeName,
    required this.onProfileTap,
    required this.onBackupTap,
    required this.onCustomersTap,
    required this.onArchiveTap,
    required this.onTransactionsTap,
    required this.onSalesReportTap,
    required this.onDeleteAllTap,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final String storeName;
  final VoidCallback onProfileTap;
  final VoidCallback onBackupTap;
  final VoidCallback onCustomersTap;
  final VoidCallback onArchiveTap;
  final VoidCallback onTransactionsTap;
  final VoidCallback onSalesReportTap;
  final VoidCallback onDeleteAllTap;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  String get _themeName {
    if (themeMode == ThemeMode.light) return 'فاتح';
    if (themeMode == ThemeMode.dark) return 'داكن';
    return 'حسب إعداد الجهاز';
  }

  // قائمة اختيار المظهر
  Future<void> _chooseTheme(BuildContext context) async {
    final mode = await showModalBottomSheet<ThemeMode>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: CustomText(
                  text: 'مظهر التطبيق',
                  style: AppTextStyles.sectionTitle,
                ),
              ),
              _ThemeOption(
                title: 'حسب إعداد الجهاز',
                icon: Icons.brightness_auto_outlined,
                selected: themeMode == ThemeMode.system,
                onTap: () => Navigator.pop(context, ThemeMode.system),
              ),
              _ThemeOption(
                title: 'فاتح',
                icon: Icons.light_mode_outlined,
                selected: themeMode == ThemeMode.light,
                onTap: () => Navigator.pop(context, ThemeMode.light),
              ),
              _ThemeOption(
                title: 'داكن',
                icon: Icons.dark_mode_outlined,
                selected: themeMode == ThemeMode.dark,
                onTap: () => Navigator.pop(context, ThemeMode.dark),
              ),
            ],
          ),
        ),
      ),
    );
    if (mode != null) onThemeModeChanged(mode);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
      children: [
        // ملف المتجر
        Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 8,
            ),
            leading: CircleAvatar(
              radius: 25,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: CustomText(
                text: NameFormatter.initials(storeName),
                style: AppTextStyles.sectionTitle,
              ),
            ),
            title: CustomText(
              text: storeName,
              style: AppTextStyles.sectionTitle,
            ),
            subtitle: const CustomText(text: 'ملف المتجر'),
            trailing: const Icon(Icons.edit_outlined),
            onTap: onProfileTap,
          ),
        ),
        const Gap(20),
        // قسم إدارة التطبيق
        _SettingsSection(
          title: 'إدارة التطبيق',
          children: [
            // زر كل المعاملات
            _SettingsTile(
              icon: Icons.receipt_long_outlined,
              title: 'كل المعاملات',
              subtitle: 'عرض سجل المعاملات وتعديلها',
              onTap: onTransactionsTap,
            ),
            // زر كشف المبيعات
            _SettingsTile(
              icon: Icons.bar_chart_rounded,
              title: 'كشف المبيعات',
              subtitle: 'عرض المبيعات حسب اليوم أو الشهر',
              onTap: onSalesReportTap,
            ),
            // زر قائمة العملاء
            _SettingsTile(
              icon: Icons.people_outline_rounded,
              title: 'قائمة العملاء',
              subtitle: 'عرض العملاء وتعديل بياناتهم',
              onTap: onCustomersTap,
            ),
            // زر أرشيف العملاء
            _SettingsTile(
              icon: Icons.inventory_2_outlined,
              title: 'أرشيف العملاء',
              subtitle: 'عرض العملاء المؤرشفين واستعادتهم',
              onTap: onArchiveTap,
            ),
            // زر النسخ الاحتياطي
            _SettingsTile(
              icon: Icons.backup_outlined,
              title: 'النسخ الاحتياطي',
              subtitle: 'حفظ البيانات أو استعادتها من ملف',
              onTap: onBackupTap,
            ),
          ],
        ),
        const Gap(16),
        // قسم المظهر
        _SettingsSection(
          title: 'المظهر',
          children: [
            _SettingsTile(
              icon: Icons.palette_outlined,
              title: 'مظهر التطبيق',
              subtitle: _themeName,
              onTap: () => _chooseTheme(context),
            ),
          ],
        ),
        const Gap(16),
        // قسم حذف البيانات
        _SettingsSection(
          title: 'حذف البيانات',
          children: [
            _SettingsTile(
              icon: Icons.delete_outline_rounded,
              title: 'حذف كل البيانات',
              subtitle: 'حذف العملاء والمعاملات وبيانات المتجر نهائيًا',
              destructive: true,
              onTap: onDeleteAllTap,
            ),
          ],
        ),
      ],
    );
  }
}

// خيار واحد من خيارات المظهر
class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: CustomText(text: title),
      trailing: selected ? const Icon(Icons.check_rounded) : null,
      onTap: onTap,
    );
  }
}

// قسم في الإعدادات
class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: CustomText(text: title, style: AppTextStyles.sectionTitle),
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}

// زر داخل قسم الإعدادات
class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? Theme.of(context).colorScheme.error : null;
    return ListTile(
      leading: Icon(icon, color: color),
      title: CustomText(
        text: title,
        style: TextStyle(color: color),
      ),
      subtitle: CustomText(text: subtitle),
      trailing: const Icon(Icons.chevron_left_rounded),
      onTap: onTap,
    );
  }
}
