import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_controller.dart';
import '../../../services/app_update_service.dart';
import '../../../services/session_service.dart';

class SplashController extends BaseController {
  @override
  void onReady() {
    super.onReady();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await Get.find<AppUpdateService>().checkForUpdate();
    await Future<void>.delayed(const Duration(milliseconds: 600));

    final session = Get.find<SessionService>();
    if (session.isLoggedIn) {
      Get.offAllNamed(AppRoutes.main);
    } else {
      Get.offAllNamed(AppRoutes.login);
    }
  }
}
