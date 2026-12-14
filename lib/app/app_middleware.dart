import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/session_service.dart';
import 'app_routes.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    final session = Get.find<SessionService>();
    // return session.isLoggedIn ? null : const RouteSettings(name: AppRoutes.login);

    return null;
  }
}
