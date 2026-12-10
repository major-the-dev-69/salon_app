import 'package:flutter/material.dart';

import '../../utils/app_dimens.dart';
import '../color/app_color.dart';

abstract class AppTheme {
  static ThemeData get light => _base(Brightness.light);
  static ThemeData get dark => _base(Brightness.dark);

  static ThemeData _base(Brightness b) {
    final isLight = b == Brightness.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColor.primary,
      brightness: b,
      secondary: AppColor.secondary,
      error: AppColor.error,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      scaffoldBackgroundColor: isLight ? AppColor.lightBg : AppColor.darkBg,
      cardColor: isLight ? AppColor.lightSurface : AppColor.darkSurface,
      cardTheme: CardThemeData(
        color: isLight ? AppColor.lightSurface : AppColor.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radius12),
        ),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: isLight ? AppColor.lightSurface : AppColor.darkSurface,
        foregroundColor: isLight ? AppColor.lightText : AppColor.darkText,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: Size.fromHeight(AppDimens.buttonHeight),
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radius12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: Size.fromHeight(AppDimens.buttonHeight),
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.primary),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radius12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isLight ? AppColor.lightSurface : AppColor.darkSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radius12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radius12),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radius12),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      textTheme: _textTheme(isLight),
    );
  }

  static TextTheme _textTheme(bool isLight) {
    final textColor = isLight ? AppColor.lightText : AppColor.darkText;
    final subTextColor = isLight ? AppColor.lightSubText : AppColor.darkSubText;

    return TextTheme(
      headlineSmall: TextStyle(
        fontSize: AppDimens.sp(22),
        fontWeight: FontWeight.w700,
        color: textColor,
      ),
      titleLarge: TextStyle(
        fontSize: AppDimens.sp(18),
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      titleMedium: TextStyle(
        fontSize: AppDimens.sp(16),
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      bodyLarge: TextStyle(
        fontSize: AppDimens.sp(15),
        color: textColor,
      ),
      bodyMedium: TextStyle(
        fontSize: AppDimens.sp(14),
        color: subTextColor,
      ),
      bodySmall: TextStyle(
        fontSize: AppDimens.sp(12),
        color: subTextColor,
      ),
    );
  }
}
