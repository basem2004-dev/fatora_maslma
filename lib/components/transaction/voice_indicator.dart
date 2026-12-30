import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../common/custom_text.dart';

// شكل الميكروفون وحالة التسجيل
class VoiceIndicator extends StatelessWidget {
  const VoiceIndicator({
    super.key,
    required this.status,
    required this.levels,
    required this.diameter,
  });

  final String status;
  final ValueListenable<List<double>> levels;
  final double diameter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Column(
      children: [
        SizedBox.square(
          dimension: diameter,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: dark
                  ? AppColors.darkVoiceContainer
                  : AppColors.lightVoiceContainer,
            ),
            child: Center(
              child: CircleAvatar(
                radius: diameter * 0.4,
                backgroundColor: theme.colorScheme.surface,
                child: CircleAvatar(
                  radius: diameter * 0.315,
                  backgroundColor: AppColors.primary,
                  child: CustomPaint(
                    size: Size.square(diameter * 0.32),
                    painter: const _MicrophonePainter(),
                  ),
                ),
              ),
            ),
          ),
        ),
        const Gap(14),
        Semantics(
          liveRegion: true,
          child: CustomText(
            text: status,
            textAlign: TextAlign.center,
            style: AppTextStyles.screenTitle,
            color: dark ? AppColors.mint : AppColors.primary,
          ),
        ),
        const Gap(14),
        _VoiceWave(levels: levels),
      ],
    );
  }
}

// موجة الصوت المتحركة
class _VoiceWave extends StatelessWidget {
  const _VoiceWave({required this.levels});

  final ValueListenable<List<double>> levels;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final active = dark ? AppColors.mint : AppColors.voiceWave;
    final muted = dark
        ? AppColors.darkPrimaryContainer
        : AppColors.voiceWaveMuted;

    return SizedBox(
      height: 66,
      child: ValueListenableBuilder<List<double>>(
        valueListenable: levels,
        builder: (context, samples, child) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (var i = 0; i < samples.length; i++)
              AnimatedContainer(
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 100),
                width: 9,
                height: 10 + samples[i] * 54,
                decoration: BoxDecoration(
                  color: const {1, 5, 7, 10}.contains(i) ? muted : active,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// رسم أيقونة الميكروفون
class _MicrophonePainter extends CustomPainter {
  const _MicrophonePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = AppColors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2;
    canvas.save();
    canvas.scale(size.width / 80);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(28, 2, 24, 46),
        const Radius.circular(4),
      ),
      stroke,
    );
    canvas.drawPath(
      Path()
        ..moveTo(11, 35)
        ..cubicTo(11, 74, 69, 74, 69, 35)
        ..moveTo(40, 64)
        ..lineTo(40, 77)
        ..moveTo(28, 77)
        ..lineTo(52, 77),
      stroke,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MicrophonePainter oldDelegate) => false;
}
