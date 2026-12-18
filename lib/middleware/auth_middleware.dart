import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';

/// Route Middleware untuk melindungi halaman workspace agar hanya dapat diakses setelah login.
class AuthMiddleware extends GetMiddleware {
  final storage = const FlutterSecureStorage();

  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    // Dicek secara sync melalui state AuthController; token async dicek di SplashPage.
    final bool sudahLogin = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>().isLoggedIn.value
        : false;
    return sudahLogin ? null : const RouteSettings(name: '/login');
  }
}

