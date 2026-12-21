import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class ArchiveNotice extends StatelessWidget {
  const ArchiveNotice({super.key, this.inDetails = false});

  final bool inDetails;

  @override
  Widget build(BuildContext context) {
    final dark = inDetails && Theme.of(context).brightness == Brightness.dark;
    return Container(
      constraints: const BoxConstraints(minHeight: AppSpacing.controlHeight),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: dark
            ? AppColors.darkArchiveBackground
            : AppColors.lightArchiveBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (inDetails) ...[
            Icon(
              Icons.inventory_2_outlined,
              size: 18,
              color: dark ? AppColors.paidContainer : AppColors.archiveIcon,
            ),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Text(
              inDetails
                  ? 'عميل مؤرشف - لا يمكن إضافة معاملات جديدة'
                  : 'هؤلاء العملاء لا تظهر لهم معاملات جديدة',
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(
                color: dark
                    ? AppColors.lightArchiveBackground
                    : AppColors.archiveText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
