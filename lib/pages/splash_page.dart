import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../config/app_constants.dart';
import '../controllers/auth_controller.dart';

/// Halaman awal (Poin 01: Alur Autentikasi Mobile)
/// Mengecek apakah token tersimpan di FlutterSecureStorage sebelum menentukan rute.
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
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.lock_person_rounded,
                    size: 56,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  AppConstants.appTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppConstants.institutionInfo,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 28),
                const CircularProgressIndicator(),
                const SizedBox(height: 14),
                const Text('Memeriksa token sesi di Secure Storage...'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

