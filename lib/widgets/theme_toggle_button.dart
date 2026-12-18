import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';

/// Tombol ikon untuk berpindah antara tema terang dan gelap. Pilihan disimpan
/// oleh [AuthController.toggleTheme] sehingga diingat saat aplikasi dibuka lagi.
/// Tersedia di Welcome, Login, bar atas workspace, dan Pengaturan (saklar).
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Obx(() {
      final dark = auth.isDarkMode.value;
      return IconButton(
        tooltip: dark ? 'Tema terang' : 'Tema gelap',
        onPressed: auth.toggleTheme,
        icon: Icon(
          dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
        ),
      );
    });
  }
}
