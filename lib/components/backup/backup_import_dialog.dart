import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../common/custom_button.dart';
import '../common/custom_text.dart';

// نافذة تأكيد استيراد النسخة الاحتياطية
class BackupImportDialog {
  static Future<bool> show(BuildContext context, String fileName) async {
    final colors = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 34, vertical: 24),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.debtContainer,
                child: Icon(
                  Icons.file_download_outlined,
                  size: 38,
                  color: colors.error,
                ),
              ),
              const Gap(18),
              const CustomText(
                text: 'استيراد نسخة',
                style: AppTextStyles.screenTitle,
              ),
              const Gap(12),
              CustomText(
                text: fileName,
                textAlign: TextAlign.center,
                weight: FontWeight.w600,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const Gap(10),
              const CustomText(
                text: 'سيتم استبدال كل العملاء والمعاملات الحالية بمحتوى الملف. لا يمكن التراجع بعد التأكيد.',
                textAlign: TextAlign.center,
              ),
              const Gap(26),
              // زر الاستيراد
              CustomButton(
                width: 194,
                text: 'نعم، استيراد',
                color: colors.error,
                onTap: () => Navigator.pop(context, true),
              ),
              const Gap(12),
              // زر الإلغاء
              CustomButton(
                width: 194,
                text: 'إلغاء',
                outlined: true,
                onTap: () => Navigator.pop(context, false),
              ),
            ],
          ),
        ),
      ),
    );
    return confirmed == true;
  }
}
