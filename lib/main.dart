import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'bindings/notes_binding.dart';
import 'config/app_constants.dart';
import 'config/app_theme.dart';
import 'controllers/auth_controller.dart';
import 'middleware/auth_middleware.dart';
import 'pages/daftar_catatan_page.dart';
import 'pages/login_page.dart';
import 'pages/profile_setup_page.dart';
import 'pages/register_page.dart';
import 'pages/splash_page.dart';
import 'pages/welcome_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  Get.put(AuthController());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  final String initialRoute;

  const MyApp({super.key, this.initialRoute = '/splash'});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return Obx(
      () {
        final duration = auth.reduceMotion.value
            ? Duration.zero
            : const Duration(milliseconds: 220);

        return GetMaterialApp(
          title: AppConstants.shortTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: auth.isDarkMode.value ? ThemeMode.dark : ThemeMode.light,
          initialRoute: initialRoute,
          getPages: [
            GetPage(name: '/splash', page: () => const SplashPage()),
            GetPage(
              name: '/welcome',
              page: () => const WelcomePage(),
              transition: Transition.fadeIn,
              transitionDuration: duration,
            ),
            GetPage(
              name: '/login',
              page: () => const LoginPage(),
              transition: Transition.fadeIn,
              transitionDuration: duration,
            ),
            GetPage(
              name: '/register',
              page: () => const RegisterPage(),
              transition: Transition.fadeIn,
              transitionDuration: duration,
            ),
            GetPage(
              name: '/profile-setup',
              page: () => const ProfileSetupPage(),
              middlewares: [AuthMiddleware()],
              transition: Transition.fadeIn,
              transitionDuration: duration,
            ),
            GetPage(
              name: '/catatan',
              page: () => const DaftarCatatanPage(),
              binding: NotesBinding(),
              middlewares: [AuthMiddleware()],
            ),
          ],
        );
      },
    );
  }
}
