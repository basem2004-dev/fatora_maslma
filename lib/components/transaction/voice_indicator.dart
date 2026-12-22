import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class VoiceIndicator extends StatelessWidget {
  const VoiceIndicator({
    super.key,
    required this.listening,
    required this.status,
  });

  final bool listening;
  final String status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Column(
      children: [
        Container(
          width: 246,
          height: 246,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: dark
                ? AppColors.darkVoiceContainer
                : AppColors.lightVoiceContainer,
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.colorScheme.surface,
            ),
            child: const CircleAvatar(
              backgroundColor: AppColors.primary,
              child: Icon(
                Icons.mic_none_rounded,
                color: AppColors.white,
                size: 86,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Semantics(
          liveRegion: true,
          child: Text(
            status,
            textAlign: TextAlign.center,
            style: AppTextStyles.screenTitle.copyWith(
              color: dark ? AppColors.darkHelperText : AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 14),
        _VoiceWave(
          active: listening && !MediaQuery.disableAnimationsOf(context),
        ),
      ],
    );
  }
}

class _VoiceWave extends StatefulWidget {
  const _VoiceWave({required this.active});

  final bool active;

  @override
  State<_VoiceWave> createState() => _VoiceWaveState();
}

class _VoiceWaveState extends State<_VoiceWave>
    with SingleTickerProviderStateMixin {
  static const _heights = [16, 28, 47, 18, 46, 56, 24, 42, 64, 32, 52, 36, 24];
  static const _mutedBars = {1, 5, 7, 9};

  late final _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void initState() {
    super.initState();
    if (widget.active) _animation.repeat();
  }

  @override
  void didUpdateWidget(_VoiceWave oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active == oldWidget.active) return;
    if (widget.active) {
      _animation.repeat();
    } else {
      _animation.reset();
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  double _barHeight(int index) {
    final height = _heights[index].toDouble();
    if (!widget.active) return height;

    final angle = _animation.value * 2 * math.pi + index;
    return height * (0.72 + 0.28 * math.sin(angle));
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 66,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (var index = 0; index < _heights.length; index++)
              Container(
                width: 9,
                height: _barHeight(index),
                decoration: BoxDecoration(
                  color: _mutedBars.contains(index)
                      ? AppColors.voiceWaveMuted
                      : AppColors.voiceWave,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
