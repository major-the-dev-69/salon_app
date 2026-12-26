import 'package:flutter/material.dart';

import '../../utils/app_dimens.dart';
import '../color/app_color.dart';

abstract class AppTheme {
  static ThemeData get light => _base(Brightness.light);
  static ThemeData get dark => _base(Brightness.dark);

  static ThemeData _base(Brightness b) {
    final isLight = b == Brightness.light;
    final surface = isLight ? AppColor.lightSurface : AppColor.darkSurface;
    final background = isLight ? AppColor.lightBg : AppColor.darkBg;
    final textColor = isLight ? AppColor.lightText : AppColor.darkText;
    final subTextColor = isLight ? AppColor.lightSubText : AppColor.darkSubText;
    final outlineColor = isLight
        ? const Color(0xFFE5D6DC)
        : const Color(0xFF4A2535);

    final baseScheme = ColorScheme.fromSeed(
      seedColor: AppColor.primary,
      brightness: b,
      secondary: AppColor.secondary,
      error: AppColor.error,
    );

    final scheme = baseScheme.copyWith(
      surface: surface,
      onSurface: textColor,
      onSurfaceVariant: subTextColor,
      outlineVariant: outlineColor,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: surface,
      cardColor: surface,
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radius12),
          side: BorderSide(color: outlineColor.withValues(alpha: 0.6)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: outlineColor.withValues(alpha: 0.6),
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.primary,
        textColor: textColor,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppDimens.dp(14),
          vertical: AppDimens.dp(2),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radius12),
          side: BorderSide(color: outlineColor),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radius12),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: surface,
        foregroundColor: textColor,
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
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radius12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radius12),
          borderSide: BorderSide(color: outlineColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radius12),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      textTheme: _textTheme(textColor, subTextColor),
    );
  }

  static TextTheme _textTheme(Color textColor, Color subTextColor) {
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
      bodyLarge: TextStyle(fontSize: AppDimens.sp(15), color: textColor),
      bodyMedium: TextStyle(fontSize: AppDimens.sp(14), color: subTextColor),
      bodySmall: TextStyle(fontSize: AppDimens.sp(12), color: subTextColor),
    );
  }
}
