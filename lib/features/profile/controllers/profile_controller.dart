import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/base_controller.dart';
import '../../../core/localization/localization_service.dart';
import '../../../services/session_service.dart';
import '../../../services/theme_service.dart';

class ProfileController extends BaseController {
  SessionService get session => Get.find<SessionService>();
  ThemeService get themeService => Get.find<ThemeService>();
  LocalizationService get localizationService =>
      Get.find<LocalizationService>();

  void setTheme(ThemeMode mode) => themeService.setTheme(mode);

  void setLocale(Locale locale) => localizationService.changeLocale(locale);

  Future<void> logout() => session.logout();
}
