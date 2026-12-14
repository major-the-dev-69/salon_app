import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../core/localization/localization_service.dart';
import '../core/network/api_services.dart';
import '../services/app_update_service.dart';
import '../services/firebase_notification_services.dart';
import '../services/location_service.dart';
import '../services/salon_context_service.dart';
import '../services/session_service.dart';
import '../services/storage_service.dart';
import '../services/theme_service.dart';

Future<void> initApp() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  await GetStorage.init();

  // ---- Permanent core services ----
  Get.put<StorageService>(StorageService(), permanent: true);
  await Get.putAsync<SessionService>(
    () => SessionService().init(),
    permanent: true,
  );
  Get.put<ThemeService>(ThemeService(), permanent: true);
  Get.put<LocalizationService>(LocalizationService(), permanent: true);
  Get.put<SalonContextService>(SalonContextService(), permanent: true);
  Get.put<ApiService>(ApiService(), permanent: true);
  Get.put<LocationService>(LocationService(), permanent: true);

  await Get.putAsync<FirebaseNotificationService>(
    () => FirebaseNotificationService().init(),
    permanent: true,
  );
  Get.put<AppUpdateService>(AppUpdateService(), permanent: true);
}
