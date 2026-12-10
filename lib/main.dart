import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'bindings/notes_binding.dart';
import 'config/app_constants.dart';
import 'controllers/auth_controller.dart';
import 'middleware/auth_middleware.dart';
import 'pages/daftar_catatan_page.dart';
import 'pages/login_page.dart';
import 'pages/materi_detail_page.dart';
import 'pages/register_page.dart';
import 'pages/splash_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  Get.put(AuthController()); // Daftarkan sekali di awal, dipakai di seluruh app
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  final String initialRoute;

  const MyApp({super.key, this.initialRoute = '/login'});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return Obx(
      () => GetMaterialApp(
        title: AppConstants.shortTitle,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF0F766E),
            brightness: Brightness.light,
          ),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF14B8A6),
            brightness: Brightness.dark,
          ),
        ),
        themeMode: auth.isDarkMode.value ? ThemeMode.dark : ThemeMode.light,
        initialRoute: initialRoute,
        getPages: [
          GetPage(name: '/splash', page: () => const SplashPage()),
          GetPage(name: '/login', page: () => const LoginPage()),
          GetPage(name: '/register', page: () => const RegisterPage()),
          GetPage(
            name: '/catatan',
            page: () => const DaftarCatatanPage(),
            binding: NotesBinding(),
            middlewares: [AuthMiddleware()], // Wajib login untuk akses halaman ini
          ),
          GetPage(name: '/materi', page: () => const MateriDetailPage()),
        ],
      ),
    );
  }
}
