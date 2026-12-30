import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'repositories/theme_preference_repository.dart';
import 'screens/splash/splash_screen.dart';

// بداية تشغيل التطبيق
void main() {
  runApp(const MainApp());
}

// التطبيق كاملًا: الاسم واللغة والمظهر
class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  final _themePreferences = ThemePreferenceRepository();
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _loadThemeMode();
  }

  // قراءة المظهر المحفوظ (فاتح أو داكن)
  Future<void> _loadThemeMode() async {
    try {
      final mode = await _themePreferences.load();
      if (mounted) setState(() => _themeMode = mode);
    } catch (_) {
      // عند تعذّر القراءة نبقى على مظهر الجهاز
    }
  }

  // تغيير المظهر وحفظه
  Future<void> _changeThemeMode(ThemeMode mode) async {
    setState(() => _themeMode = mode);
    try {
      await _themePreferences.save(mode);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'فاتورة',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      // أول شاشة تظهر هي شاشة البداية
      home: SplashScreen(
        themeMode: _themeMode,
        onThemeModeChanged: _changeThemeMode,
      ),
    );
  }
}
