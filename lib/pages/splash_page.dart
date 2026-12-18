import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../config/app_constants.dart';
import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../widgets/flo_mascot.dart';

/// 01A — Halaman Splash: menampilkan logo TUDOO & Flo lalu memeriksa sesi tersimpan.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _verifySavedToken();
    });
  }

  Future<void> _verifySavedToken() async {
    await Get.find<AuthController>().checkSession();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s24),
            child: Obx(
              () => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FloMascot(
                    size: 120,
                    mood: FloMood.happy,
                    reduceMotion: auth.reduceMotion.value,
                  ),
                  const SizedBox(height: AppSpacing.s20),
                  const TudooLogo(size: 44),
                  const SizedBox(height: AppSpacing.s8),
                  Text(
                    AppConstants.appTagline,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.s32),
                  const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  Text(
                    'Memuat ruang kerja TUDOO...',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
