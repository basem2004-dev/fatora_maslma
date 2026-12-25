import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_text_styles.dart';
import '../../models/voice_parse_result.dart';
import '../common/custom_button.dart';
import '../common/custom_text.dart';

class VoiceParseDialog extends StatefulWidget {
  const VoiceParseDialog({super.key, required this.parsing});

  final Future<VoiceParseResult> parsing;

  // يرجع null إذا اختار المستخدم المتابعة يدويًا قبل وصول النتيجة.
  static Future<VoiceParseResult?> show(
    BuildContext context,
    Future<VoiceParseResult> parsing,
  ) {
    return showDialog<VoiceParseResult>(
      context: context,
      barrierDismissible: false,
      builder: (_) => VoiceParseDialog(parsing: parsing),
    );
  }

  @override
  State<VoiceParseDialog> createState() => _VoiceParseDialogState();
}

class _VoiceParseDialogState extends State<VoiceParseDialog> {
  @override
  void initState() {
    super.initState();
    _waitForResult();
  }

  Future<void> _waitForResult() async {
    final result = await widget.parsing;
    // قد تصل النتيجة أثناء إغلاق النافذة، فلا نغلق الشاشة التي تحتها.
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(24),
      constraints: const BoxConstraints.tightFor(width: 315),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          children: [
            const CircularProgressIndicator(),
            const Gap(22),
            const CustomText(
              text: 'جارٍ تحليل المعاملة…',
              style: AppTextStyles.sectionTitle,
              textAlign: TextAlign.center,
            ),
            const Gap(28),
            CustomButton(
              width: 193,
              text: 'المتابعة يدويًا',
              outlined: true,
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
