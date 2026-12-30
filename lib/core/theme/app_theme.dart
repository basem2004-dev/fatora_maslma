import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

// مظهر التطبيق الفاتح والداكن
class AppTheme {
  static final ThemeData lightTheme = _buildTheme(Brightness.light);
  static final ThemeData darkTheme = _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final background = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final text = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final outline = isDark ? AppColors.darkOutline : AppColors.lightOutline;
    final inputBorder = isDark
        ? AppColors.darkInputBorder
        : AppColors.lightInputBorder;
    final scrim = isDark ? AppColors.darkScrim : AppColors.lightScrim;

    final colors = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: brightness,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      primaryContainer: isDark
          ? AppColors.darkPrimaryContainer
          : AppColors.lightPrimaryContainer,
      onPrimaryContainer: isDark ? AppColors.mint : AppColors.primary,
      secondary: AppColors.mint,
      onSecondary: AppColors.lightTextPrimary,
      secondaryContainer: AppColors.mint,
      onSecondaryContainer: AppColors.black,
      surface: surface,
      surfaceContainerLow: surface,
      surfaceContainer: isDark
          ? AppColors.darkSurfaceMuted
          : AppColors.lightSurfaceMuted,
      onSurface: text,
      onSurfaceVariant: secondaryText,
      outline: outline,
      outlineVariant: inputBorder,
      error: AppColors.error,
      onError: AppColors.white,
    );

    const radius = BorderRadius.all(Radius.circular(16));
    const shape = RoundedRectangleBorder(borderRadius: radius);
    final buttonStyle = FilledButton.styleFrom(
      backgroundColor: colors.primary,
      foregroundColor: colors.onPrimary,
      minimumSize: const Size(64, 56),
      shape: shape,
      textStyle: AppTextStyles.button,
    );
    final fieldBorder = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: inputBorder),
    );
    final errorBorder = fieldBorder.copyWith(
      borderSide: BorderSide(color: colors.error, width: 2),
    );

    return ThemeData(
      fontFamily: AppTextStyles.fontFamily,
      colorScheme: colors,
      scaffoldBackgroundColor: background,
      textTheme: TextTheme(
        headlineSmall: AppTextStyles.balance,
        titleLarge: AppTextStyles.screenTitle,
        titleMedium: AppTextStyles.customerName,
        bodyMedium: AppTextStyles.body,
        bodySmall: AppTextStyles.navigationLabel.copyWith(color: secondaryText),
        labelLarge: AppTextStyles.fieldLabel,
        labelMedium: AppTextStyles.transactionType,
      ),
      // الشريط العلوي
      appBarTheme: AppBarThemeData(
        backgroundColor: surface,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: AppTextStyles.screenTitle.copyWith(color: text),
      ),
      // البطاقات
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: shape.copyWith(
          side: isDark
              ? BorderSide.none
              : BorderSide(color: outline, width: 0.5),
        ),
      ),

      // الأزرار
      filledButtonTheme: FilledButtonThemeData(style: buttonStyle),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: buttonStyle.copyWith(
          elevation: const WidgetStatePropertyAll(0.0),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: text,
          minimumSize: const Size(64, 56),
          side: BorderSide(color: outline),
          shape: shape,
          textStyle: AppTextStyles.button,
        ),
      ),
      // خانات الكتابة
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: surface,
        labelStyle: AppTextStyles.fieldLabel,
        hintStyle: AppTextStyles.body.copyWith(color: secondaryText),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 18,
        ),
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
        errorBorder: errorBorder,
        focusedErrorBorder: errorBorder,
      ),

      // شريط التنقل السفلي
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: background,
        elevation: 0,
        indicatorColor: AppColors.mint,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? colors.onSecondaryContainer : text,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return AppTextStyles.navigationLabel.copyWith(
            color: selected ? colors.onPrimaryContainer : text,
          );
        }),
      ),
      // النوافذ المنبثقة
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        titleTextStyle: AppTextStyles.screenTitle.copyWith(color: text),
        contentTextStyle: AppTextStyles.body.copyWith(color: secondaryText),
        barrierColor: scrim,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: outline),
        ),
      ),
      // القوائم التي تفتح من الأسفل
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        modalBarrierColor: isDark ? AppColors.darkSheetScrim : scrim,
        dragHandleColor: AppColors.customerPickerHandle,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      // رسائل النجاح والخطأ
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.success,
        contentTextStyle: AppTextStyles.sectionTitle.copyWith(
          color: AppColors.onPrimary,
        ),
        shape: shape,
      ),
    );
  }
}
