import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../base/base_controller.dart';
import '../../../components/app_snack_bar.dart';
import '../../../core/localization/localization_service.dart';
import '../../../services/session_service.dart';
import '../../../services/theme_service.dart';

class ProfileController extends BaseController {
  SessionService get session => Get.find<SessionService>();
  ThemeService get themeService => Get.find<ThemeService>();
  LocalizationService get localizationService =>
      Get.find<LocalizationService>();

  final appVersion = '1.0.0'.obs;
  final notificationsEnabled = true.obs;
  final currentLocaleCode = 'en'.obs;

  @override
  void onInit() {
    super.onInit();
    currentLocaleCode.value = Get.locale?.languageCode == 'hi' ? 'hi' : 'en';
    _loadAppVersion();
  }

  Future<void> _loadAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (info.version.isNotEmpty) {
        appVersion.value = info.version;
      }
    } catch (_) {}
  }

  void setTheme(ThemeMode mode) => themeService.setTheme(mode);

  void setLocale(Locale locale) {
    currentLocaleCode.value = locale.languageCode;
    localizationService.changeLocale(locale);
  }

  void toggleNotifications(bool value) {
    notificationsEnabled.value = value;
    AppSnackBar.info('notifications_coming_soon'.tr);
  }

  void showHelpSupport() {
    AppSnackBar.info('help_support_msg'.tr);
  }

  Future<void> logout() => session.logout();
}
