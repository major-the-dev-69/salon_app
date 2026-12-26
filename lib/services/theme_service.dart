import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'storage_service.dart';

class ThemeService extends GetxService {
  static const _key = 'theme_mode';
  StorageService get _box => Get.find<StorageService>();

  final Rx<ThemeMode> currentThemeMode = ThemeMode.system.obs;

  @override
  void onInit() {
    super.onInit();
    currentThemeMode.value = _readStoredMode();
  }

  ThemeMode get themeMode => _readStoredMode();

  ThemeMode _readStoredMode() {
    switch (_box.read<String>(_key)) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setTheme(ThemeMode mode) async {
    currentThemeMode.value = mode;
    await _box.write(_key, mode.name);
    Get.changeThemeMode(mode);
  }
}
