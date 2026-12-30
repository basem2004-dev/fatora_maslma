import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../components/backup/backup_import_dialog.dart';
import '../../components/common/custom_button.dart';
import '../../components/common/custom_text.dart';
import '../../components/common/feedback_snack_bar.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../repositories/fatora_repository.dart';

// شاشة النسخ الاحتياطي
class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key, required this.repository});

  final FatoraRepository repository;

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  bool _busy = false;

  // حفظ نسخة احتياطية في ملف
  Future<void> _exportBackup() async {
    final repository = widget.repository;
    if (_busy || !FatoraRepository.supported) return;
    setState(() => _busy = true);
    try {
      final saved = await repository.exportBackup();
      if (mounted && saved) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: CustomText(text: 'تم حفظ النسخة الاحتياطية')),
        );
      }
    } catch (error) {
      if (mounted) {
        showErrorSnackBar(context, 'تعذّر حفظ النسخة الاحتياطية', error: error);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // استرداد البيانات من ملف
  Future<void> _importBackup() async {
    final repository = widget.repository;
    if (_busy || !FatoraRepository.supported) return;
    setState(() => _busy = true);
    try {
      final name = await repository.pickBackup();
      if (!mounted || name == null) return;
      setState(() => _busy = false);
      final confirmed = await BackupImportDialog.show(context, name);
      if (!mounted || !confirmed) return;
      setState(() => _busy = true);
      await repository.importBackup();
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        showErrorSnackBar(
          context,
          'تعذّر استيراد النسخة الاحتياطية',
          error: error,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final enabled = !_busy && FatoraRepository.supported;
    final dark = colors.brightness == Brightness.dark;
    final warning = dark ? AppColors.debtContainer : colors.error;
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(
          title: const CustomText(text: 'النسخ الاحتياطي'),
          toolbarHeight: AppSpacing.appBarHeight,
          leading: BackButton(
            onPressed: () {
              if (!_busy) Navigator.pop(context);
            },
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageHorizontal,
              vertical: 54,
            ),
            children: [
              if (!FatoraRepository.supported)
                const Padding(
                  padding: EdgeInsets.only(bottom: 24),
                  child: CustomText(
                    text: 'النسخ الاحتياطي متاح على أندرويد فقط.',
                  ),
                ),
              // زر إنشاء نسخة احتياطية
              CustomButton(
                text: 'إنشاء نسخة احتياطية الآن',
                onTap: enabled ? _exportBackup : null,
                icon: Icons.cloud_upload_outlined,
                iconSize: 30,
                height: AppSpacing.controlHeight,
              ),
              const Gap(8),
              const CustomText(
                text: 'احفظ الملف على جهازك وانقله إلى مكان آمن.',
                textAlign: TextAlign.center,
              ),
              const Gap(36),
              const CustomText(
                text: 'استرداد نسخة',
                style: AppTextStyles.screenTitle,
              ),
              const Gap(16),
              // تحذير استبدال البيانات الحالية
              Container(
                decoration: BoxDecoration(
                  color: colors.error.withValues(alpha: dark ? 0.15 : 0.09),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: warning, width: 1.5),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 18,
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: warning),
                    const Gap(8),
                    const Expanded(
                      child: Column(
                        children: [
                          CustomText(
                            text: 'سيتم استبدال بياناتك الحالية',
                            style: AppTextStyles.sectionTitle,
                            textAlign: TextAlign.center,
                          ),
                          Gap(4),
                          CustomText(
                            text: 'ننصحك بإنشاء نسخة احتياطية قبل الاسترداد.',

                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(22),
              // زر اختيار ملف نسخة
              CustomButton(
                text: 'اختيار ملف نسخة',
                onTap: enabled ? _importBackup : null,
                height: AppSpacing.controlHeight,
                outlined: true,
                color: colors.surface,
                textColor: colors.onPrimaryContainer,
                side: BorderSide(color: colors.primary, width: 2),
              ),
              if (_busy)
                const Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: LinearProgressIndicator(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
