import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../config/app_constants.dart';
import '../services/auth_service.dart';

/// Controller terpusat untuk mengelola status autentikasi, token terenkripsi,
/// dan preferensi UI (tema & daftar anggota kelompok).
class AuthController extends GetxController {
  final FlutterSecureStorage storage;
  final AuthService authService;
  final GetStorage prefs;

  AuthController({
    FlutterSecureStorage? storage,
    AuthService? authService,
    GetStorage? prefs,
  })  : storage = storage ?? const FlutterSecureStorage(),
        authService = authService ?? AuthService(),
        prefs = prefs ?? GetStorage();

  final isLoggedIn = false.obs;
  final isLoading = false.obs;
  final isCheckingSession = true.obs;
  final isSimulationMode = false.obs;
  final token = ''.obs;
  final userEmail = ''.obs;
  final apiKey = ''.obs;
  final isDarkMode = false.obs;
  final anggotaKelompok = <AnggotaKelompok>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadUiPreferences();
  }

  void _loadUiPreferences() {
    // GetStorage hanya dipakai untuk data non-sensitif (preferensi UI).
    isDarkMode.value = prefs.read<bool>(AppConstants.prefDarkModeKey) ?? false;

    final rawMembers = prefs.read<List<dynamic>>(AppConstants.prefGroupMembersKey);
    if (rawMembers != null && rawMembers.isNotEmpty) {
      anggotaKelompok.assignAll(
        rawMembers
            .whereType<Map>()
            .map((m) => AnggotaKelompok.fromJson(Map<String, dynamic>.from(m)))
            .toList(),
      );
    } else {
      anggotaKelompok.assignAll(AppConstants.defaultAnggotaKelompok);
    }
  }

  /// Alur 01: Cek token tersimpan di FlutterSecureStorage saat startup.
  Future<void> checkSession({bool autoNavigate = true}) async {
    isCheckingSession.value = true;
    try {
      final savedToken = await storage.read(key: AppConstants.secureTokenKey);
      final savedEmail = await storage.read(key: AppConstants.secureEmailKey);
      final savedApiKey = await storage.read(key: AppConstants.secureApiKey);

      if (savedApiKey != null && savedApiKey.isNotEmpty) {
        apiKey.value = savedApiKey;
      }

      if (savedToken != null && savedToken.isNotEmpty) {
        token.value = savedToken;
        userEmail.value = savedEmail ?? AppConstants.demoEmail;
        isLoggedIn.value = true;
        if (autoNavigate) {
          Get.offAllNamed('/catatan');
        }
      } else {
        token.value = '';
        userEmail.value = '';
        isLoggedIn.value = false;
        if (autoNavigate) {
          Get.offAllNamed('/login');
        }
      }
    } finally {
      isCheckingSession.value = false;
    }
  }

  /// Alur 03 & 05 & 06: Login via REST API reqres.in lalu simpan token terenkripsi.
  Future<void> login(
    String email,
    String password, {
    String? customApiKey,
  }) async {
    isLoading.value = true;
    try {
      final effectiveKey = customApiKey ?? apiKey.value;
      if (customApiKey != null) {
        apiKey.value = customApiKey.trim();
        await storage.write(
          key: AppConstants.secureApiKey,
          value: apiKey.value,
        );
      }

      final String receivedToken;
      if (isSimulationMode.value) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
        receivedToken = _buildSampleJwt(email.trim());
      } else {
        receivedToken = await authService.loginApi(
          email,
          password,
          apiKey: effectiveKey,
        );
      }

      await storage.write(
        key: AppConstants.secureTokenKey,
        value: receivedToken,
      );
      await storage.write(
        key: AppConstants.secureEmailKey,
        value: email.trim(),
      );

      token.value = receivedToken;
      userEmail.value = email.trim();
      isLoggedIn.value = true;

      Get.snackbar(
        'Login Berhasil',
        isSimulationMode.value
            ? 'Token JWT simulasi tersimpan aman di Secure Storage'
            : 'Token dari reqres.in tersimpan aman di Secure Storage',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );

      Get.offAllNamed('/catatan');
    } catch (e) {
      Get.snackbar(
        'Login Gagal',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 4),
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Register akun baru via POST /api/register lalu simpan token ke Secure Storage.
  Future<void> register(
    String email,
    String password, {
    String? fullName,
    String? customApiKey,
  }) async {
    isLoading.value = true;
    try {
      final effectiveKey = customApiKey ?? apiKey.value;
      if (customApiKey != null) {
        apiKey.value = customApiKey.trim();
        await storage.write(
          key: AppConstants.secureApiKey,
          value: apiKey.value,
        );
      }

      final String receivedToken;
      if (isSimulationMode.value) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
        receivedToken = _buildSampleJwt(email.trim(), name: fullName);
      } else {
        final result = await authService.registerApi(
          email,
          password,
          apiKey: effectiveKey,
        );
        receivedToken = result.token;
      }

      await storage.write(
        key: AppConstants.secureTokenKey,
        value: receivedToken,
      );
      await storage.write(
        key: AppConstants.secureEmailKey,
        value: email.trim(),
      );

      token.value = receivedToken;
      userEmail.value = email.trim();
      isLoggedIn.value = true;

      Get.snackbar(
        'Registrasi Berhasil',
        'Akun terdaftar dan token tersimpan di Secure Storage',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );

      Get.offAllNamed('/catatan');
    } catch (e) {
      Get.snackbar(
        'Registrasi Gagal',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 4),
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Hapus token sensitif dari FlutterSecureStorage lalu kembali ke /login.
  Future<void> logout() async {
    await storage.delete(key: AppConstants.secureTokenKey);
    await storage.delete(key: AppConstants.secureEmailKey);
    token.value = '';
    userEmail.value = '';
    isLoggedIn.value = false;

    Get.offAllNamed('/login');
    Get.snackbar(
      'Logout Berhasil',
      'Token sesi telah dihapus dari Secure Storage',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
    );
  }

  void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;
    prefs.write(AppConstants.prefDarkModeKey, isDarkMode.value);
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
  }

  void updateAnggotaKelompok(List<AnggotaKelompok> updated) {
    anggotaKelompok.assignAll(updated);
    prefs.write(
      AppConstants.prefGroupMembersKey,
      updated.map((e) => e.toJson()).toList(),
    );
  }

  void resetAnggotaKelompok() {
    anggotaKelompok.assignAll(AppConstants.defaultAnggotaKelompok);
    prefs.remove(AppConstants.prefGroupMembersKey);
  }

  /// Membuat contoh token berformat JWT (Header.Payload.Signature) untuk demo edukasi.
  String _buildSampleJwt(String email, {String? name}) {
    String encodePart(Map<String, dynamic> map) {
      final bytes = utf8.encode(jsonEncode(map));
      return base64UrlEncode(bytes).replaceAll('=', '');
    }

    final header = encodePart({'alg': 'HS256', 'typ': 'JWT'});
    final payload = encodePart({
      'sub': 'unipdu-si-p11',
      'email': email,
      if (name != null && name.isNotEmpty) 'name': name,
      'prodi': 'Sistem Informasi',
      'iat': DateTime.now().millisecondsSinceEpoch ~/ 1000,
    });
    const signature = 'UnipduSaintekP11SignatureDemo';
    return '$header.$payload.$signature';
  }
}

