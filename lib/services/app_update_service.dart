import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../core/network/api_constants.dart';
import '../core/network/api_services.dart';

class AppUpdateService extends GetxService {
  final RxBool isUpdateRequired = false.obs;
  final RxBool isUpdateAvailable = false.obs;

  Future<void> checkForUpdate() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final api = Get.find<ApiService>();
      final data = await api.get(
        ApiConstants.appVersion,
        queryParameters: {'version': info.version},
      );
      if (data is Map<String, dynamic>) {
        final minVersion = data['minVersion']?.toString() ?? info.version;
        final latestVersion = data['latestVersion']?.toString() ?? info.version;
        isUpdateRequired.value = _isLower(info.version, minVersion);
        isUpdateAvailable.value = _isLower(info.version, latestVersion);
        if (isUpdateRequired.value || isUpdateAvailable.value) {
          _showUpdateDialog(forced: isUpdateRequired.value);
        }
      }
    } catch (_) {
      // Ignore update check failures silently on startup.
    }
  }

  bool _isLower(String current, String target) {
    final c = current.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final t = target.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    for (var i = 0; i < 3; i++) {
      final cv = i < c.length ? c[i] : 0;
      final tv = i < t.length ? t[i] : 0;
      if (cv < tv) return true;
      if (cv > tv) return false;
    }
    return false;
  }

  void _showUpdateDialog({required bool forced}) {
    if (Get.isDialogOpen == true) return;
    Get.dialog(
      PopScope(
        canPop: !forced,
        child: AlertDialog(
          title: const Text('Update Available'),
          content: Text(
            forced
                ? 'A required update is available. Please update to continue.'
                : 'A new version of the app is available.',
          ),
          actions: [
            if (!forced)
              TextButton(
                onPressed: () => Get.back(),
                child: Text('skip'.tr),
              ),
            ElevatedButton(
              onPressed: () => Get.back(),
              child: const Text('Update'),
            ),
          ],
        ),
      ),
      barrierDismissible: !forced,
    );
  }
}
