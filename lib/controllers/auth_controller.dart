import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../config/app_constants.dart';
import '../models/taskflow_models.dart';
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

  static const String _localAccountsKey = 'local_registered_accounts';
  static const String _prefProfilesKey = 'user_profiles_map';

  final isLoggedIn = false.obs;
  final isLoading = false.obs;
  final isCheckingSession = true.obs;
  final isSimulationMode = false.obs;
  final token = ''.obs;
  final userEmail = ''.obs;
  final apiKey = ''.obs;
  final isDarkMode = false.obs;
  final anggotaKelompok = <AnggotaKelompok>[].obs;
  final userProfile = const UserProfile(
    fullName: 'Pengguna TaskFlow',
    email: '',
  ).obs;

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
        _loadProfileForEmail(userEmail.value);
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
        receivedToken = await _loginWithLocalFallback(
          email.trim(),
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
      _loadProfileForEmail(userEmail.value);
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
        receivedToken = await _registerWithLocalFallback(
          email.trim(),
          password,
          fullName: fullName,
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
      _loadProfileForEmail(userEmail.value, fallbackName: fullName);
      if (fullName != null && fullName.trim().isNotEmpty) {
        updateProfile(fullName: fullName.trim());
      }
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

  void _loadProfileForEmail(String email, {String? fallbackName}) {
    final normalized = email.trim().toLowerCase();
    final raw = prefs.read<Map<dynamic, dynamic>>(_prefProfilesKey);
    if (raw != null && raw[normalized] is Map) {
      final map = Map<String, dynamic>.from(raw[normalized] as Map);
      userProfile.value = UserProfile.fromJson(map).copyWith(email: email);
      return;
    }

    final derivedName = (fallbackName != null && fallbackName.trim().isNotEmpty)
        ? fallbackName.trim()
        : (email.contains('@') ? email.split('@').first : 'Pengguna TaskFlow');
    userProfile.value = UserProfile(
      fullName: derivedName,
      email: email,
    );
  }

  void updateProfile({
    String? fullName,
    String? roleTitle,
    String? bio,
  }) {
    final current = userProfile.value;
    final updated = current.copyWith(
      fullName: (fullName != null && fullName.trim().isNotEmpty)
          ? fullName.trim()
          : current.fullName,
      email: userEmail.value.isNotEmpty ? userEmail.value : current.email,
      roleTitle: (roleTitle != null && roleTitle.trim().isNotEmpty)
          ? roleTitle.trim()
          : current.roleTitle,
      bio: (bio != null && bio.trim().isNotEmpty) ? bio.trim() : current.bio,
    );
    userProfile.value = updated;

    final key = updated.email.trim().toLowerCase();
    if (key.isNotEmpty) {
      final raw = prefs.read<Map<dynamic, dynamic>>(_prefProfilesKey);
      final profiles = raw != null
          ? Map<String, dynamic>.from(raw)
          : <String, dynamic>{};
      profiles[key] = updated.toJson();
      prefs.write(_prefProfilesKey, profiles);
    }
  }

  Future<String> _loginWithLocalFallback(
    String email,
    String password, {
    String? apiKey,
  }) async {
    final localAccounts = await _readLocalAccounts();
    final normalizedEmail = email.toLowerCase();
    final localAccount = localAccounts[normalizedEmail];

    try {
      return await authService.loginApi(
        email,
        password,
        apiKey: apiKey,
      );
    } catch (e) {
      if (localAccount is Map<String, dynamic>) {
        if (localAccount['password'] == password) {
          return _buildSampleJwt(
            email,
            name: localAccount['name']?.toString(),
          );
        }
        throw Exception('Password tidak sesuai untuk akun terdaftar');
      }
      rethrow;
    }
  }

  Future<String> _registerWithLocalFallback(
    String email,
    String password, {
    String? fullName,
    String? apiKey,
  }) async {
    try {
      final result = await authService.registerApi(
        email,
        password,
        apiKey: apiKey,
      );
      await _saveLocalAccount(email, password, fullName: fullName);
      return result.token;
    } catch (e) {
      final message = e.toString().toLowerCase();
      final isReqresRestriction = message.contains('api key') ||
          message.contains('defined users') ||
          message.contains('401') ||
          message.contains('failed host lookup') ||
          message.contains('clientexception');
      if (!isReqresRestriction) rethrow;

      await _saveLocalAccount(email, password, fullName: fullName);
      return _buildSampleJwt(email, name: fullName);
    }
  }

  Future<Map<String, dynamic>> _readLocalAccounts() async {
    final raw = await storage.read(key: _localAccountsKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      // Abaikan data akun lokal yang korup.
    }
    return {};
  }

  Future<void> _saveLocalAccount(
    String email,
    String password, {
    String? fullName,
  }) async {
    final accounts = await _readLocalAccounts();
    accounts[email.toLowerCase()] = {
      'password': password,
      if (fullName != null && fullName.isNotEmpty) 'name': fullName,
    };
    await storage.write(
      key: _localAccountsKey,
      value: jsonEncode(accounts),
    );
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

