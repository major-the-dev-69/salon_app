import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class LocalizationService extends GetxService {
  static const _key = 'locale';

  static const fallbackLocale = Locale('en', 'US');
  static const supportedLocales = [Locale('en', 'US'), Locale('hi', 'IN')];

  static Locale get initialLocale {
    final code = GetStorage().read<String>(_key);
    if (code == null || !code.contains('_')) {
      final device = Get.deviceLocale;
      if (device != null) {
        final match = supportedLocales.firstWhereOrNull(
          (l) => l.languageCode == device.languageCode,
        );
        if (match != null) return match;
      }
      return fallbackLocale;
    }
    final parts = code.split('_');
    final saved = Locale(parts[0], parts[1]);
    return supportedLocales.firstWhereOrNull(
          (l) => l.languageCode == saved.languageCode,
        ) ??
        fallbackLocale;
  }

  void changeLocale(Locale locale) {
    GetStorage().write(_key, '${locale.languageCode}_${locale.countryCode}');
    Get.updateLocale(locale);
  }
}
