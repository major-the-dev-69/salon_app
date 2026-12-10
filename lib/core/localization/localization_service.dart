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
      return Get.deviceLocale ?? fallbackLocale;
    }
    final parts = code.split('_');
    return Locale(parts[0], parts[1]);
  }

  void changeLocale(Locale locale) {
    GetStorage().write(_key, '${locale.languageCode}_${locale.countryCode}');
    Get.updateLocale(locale);
  }
}
