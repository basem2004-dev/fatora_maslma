import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';

import '../../components/common/custom_text.dart';
import '../../components/splash/splash_logo.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../main/main_screen.dart';

void _ignoreThemeMode(ThemeMode mode) {}

// شاشة البداية
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.themeMode = ThemeMode.system,
    this.onThemeModeChanged = _ignoreThemeMode,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    // الانتقال إلى الشاشة الرئيسية بعد ثانيتين
    _timer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (context) => MainScreen(
            themeMode: widget.themeMode,
            onThemeModeChanged: widget.onThemeModeChanged,
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final messageStyle = AppTextStyles.splashMessage.copyWith(
      color: AppColors.white,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.primary,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final scale = math.min(
                1.0,
                math.min(
                  constraints.maxWidth / 393,
                  constraints.maxHeight / 852,
                ),
              );

              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      112 * scale,
                      20,
                      28 * scale,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                          children: [
                            // شعار التطبيق
                            SplashLogo(isDark: isDark, size: 214 * scale),
                            Gap(40 * scale),
                            CustomText(
                              text: 'فاتورة',
                              style: AppTextStyles.splashTitle,
                              color: AppColors.white,
                            ),
                            Gap(14 * scale),
                            CustomText(
                              text: 'دفتر ديونك بين إيديك',
                              textAlign: TextAlign.center,
                              style: messageStyle.copyWith(
                                color: AppColors.white.withValues(alpha: 0.81),
                              ),
                            ),
                            const Gap(24),
                          ],
                        ),
                        CustomText(
                          text: 'يعمل بدون إنترنت',
                          textAlign: TextAlign.center,
                          style: messageStyle,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
