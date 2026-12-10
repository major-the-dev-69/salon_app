import 'package:flutter/material.dart';

abstract class AppColor {
  // Brand (sampled from app_logo.png: deep burgundy, warm champagne gold, rose-pink accent)
  static const primary = Color(0xFF500224);
  static const primaryDark = Color(0xFF2C0116);
  static const secondary = Color(0xFFF2B97E);
  static const accent = Color(0xFFE9417E);

  static const success = Color(0xFF2E9E5B);
  static const warning = Color(0xFFF2A100);
  static const error = Color(0xFFD64545);

  // Light
  static const lightBg = Color(0xFFFAF6F7);
  static const lightSurface = Colors.white;
  static const lightText = Color(0xFF240B16);
  static const lightSubText = Color(0xFF6E5760);

  // Dark
  static const darkBg = Color(0xFF1A060F);
  static const darkSurface = Color(0xFF280B18);
  static const darkText = Color(0xFFFBF5F2);
  static const darkSubText = Color(0xFFC4A7B2);
}
