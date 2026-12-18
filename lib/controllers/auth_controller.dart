
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../config/app_constants.dart';
import '../models/tudoo_models.dart';
import '../services/auth_service.dart';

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
  static const String _prefReduceMotionKey = 'tudoo_reduce_motion';
  static const String _prefNotificationsKey = 'tudoo_notifications_enabled';

  final isLoggedIn = false.obs;
  final isLoading = false.obs;
  final isCheckingSession = true.obs;

  final token = ''.obs;
  final userEmail = ''.obs;
  final apiKey = ''.obs;
  final isDarkMode = false.obs;
<<<<<<< HEAD

=======
  final reduceMotion = false.obs;
  final notificationsEnabled = true.obs;
>>>>>>> 29b4f5c (tambah fitur ganti tema dan welcome screen)
  final anggotaKelompok = <AnggotaKelompok>[].obs;

  final userProfile = const UserProfile(
    fullName: 'Pengguna TUDOO',
    email: '',
  ).obs;

  @override
  void onInit() {
    super.onInit();
    _loadUiPreferences();
  }

  void _loadUiPreferences() {
<<<<<<< HEAD
    isDarkMode.value =
        prefs.read<bool>(AppConstants.prefDarkModeKey) ?? false;

    final rawMembers =
        prefs.read<List<dynamic>>(AppConstants.prefGroupMembersKey);
=======
    // GetStorage hanya dipakai untuk data non-sensitif (preferensi UI).
    // Belum pernah memilih tema -> ikuti tema perangkat (gelap/terang).
    isDarkMode.value = prefs.read<bool>(AppConstants.prefDarkModeKey) ??
        (WidgetsBinding.instance.platformDispatcher.platformBrightness ==
            Brightness.dark);
    reduceMotion.value = prefs.read<bool>(_prefReduceMotionKey) ?? false;
    notificationsEnabled.value =
        prefs.read<bool>(_prefNotificationsKey) ?? true;
>>>>>>> 29b4f5c (tambah fitur ganti tema dan welcome screen)

    if (rawMembers != null && rawMembers.isNotEmpty) {
      anggotaKelompok.assignAll(
        rawMembers
            .whereType<Map>()
            .map(
              (m) => AnggotaKelompok.fromJson(
                Map<String, dynamic>.from(m),
              ),
            )
            .toList(),
      );
    } else {
      anggotaKelompok.assignAll(
        AppConstants.defaultAnggotaKelompok,
      );
    }
  }

<<<<<<< HEAD
  // MEMERIKSA SESI SAAT APLIKASI DIBUKA
=======
  /// Apakah pengguna sudah pernah melewati layar Welcome (disimpan permanen).
  bool get hasSeenWelcome =>
      prefs.read<bool>(AppConstants.prefSeenWelcomeKey) ?? false;

  /// Tandai Welcome sudah dilewati agar tidak muncul lagi di pembukaan berikutnya.
  void markWelcomeSeen() {
    prefs.write(AppConstants.prefSeenWelcomeKey, true);
  }

  /// Alur 01: Cek token tersimpan di FlutterSecureStorage saat startup.
>>>>>>> 29b4f5c (tambah fitur ganti tema dan welcome screen)
  Future<void> checkSession({bool autoNavigate = true}) async {
    isCheckingSession.value = true;

    try {
      final savedToken =
          await storage.read(key: AppConstants.secureTokenKey);

      final savedEmail =
          await storage.read(key: AppConstants.secureEmailKey);

      final savedApiKey =
          await storage.read(key: AppConstants.secureApiKey);

      debugPrint(
        'TOKEN ADA: ${savedToken != null && savedToken.isNotEmpty}',
      );

      debugPrint(
        'EMAIL ADA: ${savedEmail != null && savedEmail.isNotEmpty}',
      );

      if (savedApiKey != null) {
        apiKey.value = savedApiKey;
      }

      if (savedToken != null && savedToken.isNotEmpty) {
        token.value = savedToken;
        userEmail.value = savedEmail ?? '';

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
          // Welcome hanya untuk pengguna baru; yang sudah pernah melewatinya
          // langsung ke Login.
          Get.offAllNamed(hasSeenWelcome ? '/login' : '/welcome');
        }
      }
    } catch (e) {
      debugPrint('Gagal memeriksa sesi: $e');

      token.value = '';
      userEmail.value = '';
      isLoggedIn.value = false;

      if (autoNavigate) {
        Get.offAllNamed('/login');
      }
    } finally {
      isCheckingSession.value = false;
    }
  }

  // LOGIN
  Future<void> login(
    String email,
    String password, {
    String? customApiKey,
  }) async {
    if (isLoading.value) return;

    isLoading.value = true;

    try {
      final effectiveKey =
          customApiKey?.trim() ?? apiKey.value;

      if (customApiKey != null && customApiKey.trim().isNotEmpty) {
        apiKey.value = customApiKey.trim();

        await storage.write(
          key: AppConstants.secureApiKey,
          value: apiKey.value,
        );
      }

      final receivedToken = await _loginWithLocalFallback(
        email.trim(),
        password,
        apiKey: effectiveKey,
      );

      if (receivedToken.isEmpty) {
        throw Exception('Token login tidak ditemukan.');
      }

      // SIMPAN TOKEN SEBELUM PINDAH HALAMAN
      await storage.write(
        key: AppConstants.secureTokenKey,
        value: receivedToken,
      );

      await storage.write(
        key: AppConstants.secureEmailKey,
        value: email.trim(),
      );

      // VERIFIKASI PENYIMPANAN
      final verifyToken =
          await storage.read(key: AppConstants.secureTokenKey);

      if (verifyToken == null || verifyToken.isEmpty) {
        throw Exception('Token gagal disimpan.');
      }

      token.value = verifyToken;
      userEmail.value = email.trim();

      _loadProfileForEmail(userEmail.value);
      isLoggedIn.value = true;

      Get.snackbar(
        'Login Berhasil',
        'Sesi berhasil disimpan.',
        snackPosition: SnackPosition.BOTTOM,
      );

      Get.offAllNamed('/catatan');
    } catch (e) {
      debugPrint('LOGIN ERROR: $e');

      Get.snackbar(
        'Login Gagal',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
      );
    } finally {
      isLoading.value = false;
    }
  }

  // REGISTER
  Future<void> register(
    String email,
    String password, {
    String? fullName,
    String? customApiKey,
  }) async {
    if (isLoading.value) return;

    isLoading.value = true;

    try {
      final effectiveKey =
          customApiKey?.trim() ?? apiKey.value;

      if (customApiKey != null && customApiKey.trim().isNotEmpty) {
        apiKey.value = customApiKey.trim();

        await storage.write(
          key: AppConstants.secureApiKey,
          value: apiKey.value,
        );
      }

      final receivedToken = await _registerWithLocalFallback(
        email.trim(),
        password,
        fullName: fullName,
        apiKey: effectiveKey,
      );

      if (receivedToken.isEmpty) {
        throw Exception('Token registrasi tidak ditemukan.');
      }

      await storage.write(
        key: AppConstants.secureTokenKey,
        value: receivedToken,
      );

      await storage.write(
        key: AppConstants.secureEmailKey,
        value: email.trim(),
      );

      final verifyToken =
          await storage.read(key: AppConstants.secureTokenKey);

      if (verifyToken == null || verifyToken.isEmpty) {
        throw Exception('Token gagal disimpan.');
      }

      token.value = verifyToken;
      userEmail.value = email.trim();

      _loadProfileForEmail(
        email.trim(),
        fallbackName: fullName,
      );

      if (fullName != null && fullName.trim().isNotEmpty) {
        updateProfile(fullName: fullName.trim());
      }

      isLoggedIn.value = true;

      Get.snackbar(
        'Registrasi Berhasil',
<<<<<<< HEAD
        'Akun berhasil dibuat dan sesi disimpan.',
=======
        'Akun terdaftar. Yuk lengkapi profil Anda.',
>>>>>>> 29b4f5c (tambah fitur ganti tema dan welcome screen)
        snackPosition: SnackPosition.BOTTOM,
      );

      Get.offAllNamed('/profile-setup');
    } catch (e) {
      debugPrint('REGISTER ERROR: $e');

      Get.snackbar(
        'Registrasi Gagal',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // LOGOUT
  Future<void> logout() async {
    try {
      await storage.delete(key: AppConstants.secureTokenKey);
      await storage.delete(key: AppConstants.secureEmailKey);

      token.value = '';
      userEmail.value = '';
      isLoggedIn.value = false;

      Get.offAllNamed('/login');

      Get.snackbar(
        'Logout Berhasil',
        'Sesi berhasil dihapus.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      debugPrint('LOGOUT ERROR: $e');

      Get.snackbar(
        'Logout Gagal',
        'Tidak dapat menghapus sesi.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // TEMA
  void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;

    prefs.write(
      AppConstants.prefDarkModeKey,
      isDarkMode.value,
    );

    Get.changeThemeMode(
      isDarkMode.value ? ThemeMode.dark : ThemeMode.light,
    );
  }

<<<<<<< HEAD
  // ANGGOTA KELOMPOK
=======
  void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;
    prefs.write(AppConstants.prefDarkModeKey, isDarkMode.value);
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
  }

  void toggleReduceMotion(bool value) {
    reduceMotion.value = value;
    prefs.write(_prefReduceMotionKey, value);
  }

  void toggleNotificationsEnabled(bool value) {
    notificationsEnabled.value = value;
    prefs.write(_prefNotificationsKey, value);
  }

  /// Simulasi kirim tautan pemulihan kata sandi.
  Future<void> requestPasswordReset(String email) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    Get.snackbar(
      'Tautan Reset Terkirim',
      'Instruksi pemulihan kata sandi dikirim ke ${email.trim()}.',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
    );
  }

>>>>>>> 29b4f5c (tambah fitur ganti tema dan welcome screen)
  void updateAnggotaKelompok(List<AnggotaKelompok> updated) {
    anggotaKelompok.assignAll(updated);

    prefs.write(
      AppConstants.prefGroupMembersKey,
      updated.map((e) => e.toJson()).toList(),
    );
  }

  void resetAnggotaKelompok() {
    anggotaKelompok.assignAll(
      AppConstants.defaultAnggotaKelompok,
    );

    prefs.remove(AppConstants.prefGroupMembersKey);
  }

  // PROFIL
  void _loadProfileForEmail(
    String email, {
    String? fallbackName,
  }) {
    final normalized = email.trim().toLowerCase();

    final raw = prefs.read<Map<dynamic, dynamic>>(
      _prefProfilesKey,
    );

    if (raw != null && raw[normalized] is Map) {
      final map = Map<String, dynamic>.from(
        raw[normalized] as Map,
      );

      userProfile.value =
          UserProfile.fromJson(map).copyWith(email: email);

      return;
    }

<<<<<<< HEAD
    final derivedName =
        (fallbackName != null && fallbackName.trim().isNotEmpty)
            ? fallbackName.trim()
            : (email.contains('@')
                ? email.split('@').first
                : 'Pengguna TaskFlow');

=======
    final derivedName = (fallbackName != null && fallbackName.trim().isNotEmpty)
        ? fallbackName.trim()
        : (email.contains('@') ? email.split('@').first : 'Pengguna TUDOO');
>>>>>>> 29b4f5c (tambah fitur ganti tema dan welcome screen)
    userProfile.value = UserProfile(
      fullName: derivedName,
      email: email,
    );
  }

  void updateProfile({
    String? fullName,
    String? roleTitle,
    String? bio,
    String? avatarId,
    int? dailyGoal,
    bool? remindersEnabled,
  }) {
    final current = userProfile.value;

    final updated = current.copyWith(
      fullName: (fullName != null && fullName.trim().isNotEmpty)
          ? fullName.trim()
          : current.fullName,
      email: userEmail.value.isNotEmpty
          ? userEmail.value
          : current.email,
      roleTitle: (roleTitle != null && roleTitle.trim().isNotEmpty)
          ? roleTitle.trim()
          : current.roleTitle,
<<<<<<< HEAD
      bio: (bio != null && bio.trim().isNotEmpty)
          ? bio.trim()
          : current.bio,
    );

=======
      bio: (bio != null && bio.trim().isNotEmpty) ? bio.trim() : current.bio,
      avatarId: avatarId ?? current.avatarId,
      dailyGoal: dailyGoal ?? current.dailyGoal,
      remindersEnabled: remindersEnabled ?? current.remindersEnabled,
    );
    if (remindersEnabled != null) {
      toggleNotificationsEnabled(remindersEnabled);
    }
>>>>>>> 29b4f5c (tambah fitur ganti tema dan welcome screen)
    userProfile.value = updated;

    final key = updated.email.trim().toLowerCase();

    if (key.isNotEmpty) {
      final raw = prefs.read<Map<dynamic, dynamic>>(
        _prefProfilesKey,
      );

      final profiles = raw != null
          ? Map<String, dynamic>.from(raw)
          : <String, dynamic>{};

      profiles[key] = updated.toJson();

      prefs.write(_prefProfilesKey, profiles);
    }
  }

  // LOGIN DENGAN FALLBACK AKUN LOKAL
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

        throw Exception(
          'Password tidak sesuai untuk akun terdaftar.',
        );
      }

      rethrow;
    }
  }

  // REGISTER DENGAN FALLBACK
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

      await _saveLocalAccount(
        email,
        password,
        fullName: fullName,
      );

      return result.token;
    } catch (e) {
      final message = e.toString().toLowerCase();

      final isReqresRestriction =
          message.contains('api key') ||
          message.contains('defined users') ||
          message.contains('401') ||
          message.contains('failed host lookup') ||
          message.contains('clientexception');

      if (!isReqresRestriction) {
        rethrow;
      }

      await _saveLocalAccount(
        email,
        password,
        fullName: fullName,
      );

      return _buildSampleJwt(
        email,
        name: fullName,
      );
    }
  }

  Future<Map<String, dynamic>> _readLocalAccounts() async {
    final raw = await storage.read(
      key: _localAccountsKey,
    );

    if (raw == null || raw.isEmpty) return {};

    try {
      final decoded = jsonDecode(raw);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {
      debugPrint('Data akun lokal tidak valid.');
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
      if (fullName != null && fullName.isNotEmpty)
        'name': fullName,
    };

    await storage.write(
      key: _localAccountsKey,
      value: jsonEncode(accounts),
    );
  }

  // JWT DEMO
  String _buildSampleJwt(
    String email, {
    String? name,
  }) {
    String encodePart(Map<String, dynamic> map) {
      final bytes = utf8.encode(jsonEncode(map));

      return base64UrlEncode(bytes).replaceAll('=', '');
    }

    final header = encodePart({
      'alg': 'HS256',
      'typ': 'JWT',
    });

    final payload = encodePart({
      'sub': 'tudoo-user',
      'email': email,
<<<<<<< HEAD
      'name': ?name,
      'prodi': 'Sistem Informasi',
      'iat': DateTime.now().millisecondsSinceEpoch ~/ 1000,
    });

    const signature = 'UnipduSaintekP11SignatureDemo';

=======
      if (name != null && name.isNotEmpty) 'name': name,
      'role': 'Member',
      'iat': DateTime.now().millisecondsSinceEpoch ~/ 1000,
    });
    const signature = 'TudooSessionSignature';
>>>>>>> 29b4f5c (tambah fitur ganti tema dan welcome screen)
    return '$header.$payload.$signature';
  }
}
