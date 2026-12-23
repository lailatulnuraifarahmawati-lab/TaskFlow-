import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:tugas_11/config/app_constants.dart';
import 'package:tugas_11/controllers/auth_controller.dart';
import 'package:tugas_11/main.dart';
import 'package:tugas_11/middleware/auth_middleware.dart';
import 'package:tugas_11/services/auth_service.dart';
import 'package:tugas_11/widgets/password_strength_meter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('tugas11_test_');
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      return tempDir.path;
    });
    await GetStorage.init();
  });

  tearDownAll(() async {
    try {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    } catch (_) {
      // Abaikan file lock GetStorage di Windows saat tearDownAll.
    }
  });

  setUp(() async {
    Get.reset();
    Get.testMode = true;
    await GetStorage().erase();
    FlutterSecureStorage.setMockInitialValues({});
  });

  testWidgets(
    'LoginPage menampilkan UI Login, Sign In, link Register, dan validasi form',
    (WidgetTester tester) async {
      Get.put(AuthController());

      await tester.pumpWidget(const MyApp(initialRoute: '/login'));
      await tester.pumpAndSettle();

      expect(find.text('Login'), findsOneWidget);
      expect(find.text('Sign in to your account'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Register'), findsOneWidget);

      // Submit kosong -> validasi email & password muncul
      await tester.ensureVisible(find.text('Sign In'));
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Email wajib diisi'), findsOneWidget);
      expect(find.text('Minimal 6 karakter'), findsOneWidget);

      // Email tanpa @ atau domain tidak valid -> ditolak
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'emailtanpaat',
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Email harus menggunakan @ dan domain yang valid'),
        findsOneWidget,
      );

      // Pindah ke halaman Register
      await tester.ensureVisible(find.text('Register'));
      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();

      expect(find.text('Create a new account'), findsOneWidget);
    },
  );

  testWidgets(
    'Login berhasil menyimpan token ke FlutterSecureStorage dan membuka /catatan',
    (WidgetTester tester) async {
      final mockClient = MockClient((request) async {
        expect(request.url.toString(), 'https://reqres.in/api/login');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['email'], AppConstants.demoEmail);
        expect(body['password'], AppConstants.demoPassword);
        return http.Response(jsonEncode({'token': 'QpwL5tke4Pnpja7X4'}), 200);
      });

      final controller = AuthController(
        authService: AuthService(client: mockClient),
      );
      Get.put(controller);

      await tester.pumpWidget(const MyApp(initialRoute: '/login'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        AppConstants.demoEmail,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        AppConstants.demoPassword,
      );

      await tester.ensureVisible(find.text('Sign In'));
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      expect(controller.isLoggedIn.value, isTrue);
      expect(controller.token.value, 'QpwL5tke4Pnpja7X4');
      expect(
        await controller.storage.read(key: AppConstants.secureTokenKey),
        'QpwL5tke4Pnpja7X4',
      );
      expect(find.text('Tugas & Catatan Kelompok'), findsOneWidget);
    },
  );

  test('checkSession memulihkan sesi dari token tersimpan tanpa email', () async {
    FlutterSecureStorage.setMockInitialValues({
      AppConstants.secureTokenKey: 'saved-token',
    });
    final controller = AuthController();

    await controller.checkSession(autoNavigate: false);

    expect(controller.isLoggedIn.value, isTrue);
    expect(controller.token.value, 'saved-token');
    expect(controller.userEmail.value, isEmpty);
  });

  testWidgets(
    'RegisterPage menolak password lemah, menerima kombinasi kuat, dan navigasi ke MateriDetailPage',
    (WidgetTester tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Missing API key'}),
          401,
        );
      });
      final controller = AuthController(
        authService: AuthService(client: mockClient),
      );
      Get.put(controller);

      await tester.pumpWidget(const MyApp(initialRoute: '/register'));
      await tester.pumpAndSettle();

      expect(find.text('Create a new account'), findsOneWidget);
      expect(find.byType(KnitPasswordStrengthMeter), findsOneWidget);

      await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Register'));
      await tester.tap(find.widgetWithText(ElevatedButton, 'Register'));
      await tester.pumpAndSettle();

      expect(find.text('Nama wajib diisi'), findsOneWidget);
      expect(find.text('Email wajib diisi'), findsOneWidget);
      expect(find.text('Password wajib diisi'), findsOneWidget);
      expect(find.text('Konfirmasi password wajib diisi'), findsOneWidget);

      // Isi email tanpa @ -> ditolak
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nama Lengkap'),
        'Budi Santoso',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'buditanpaat',
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Email harus menggunakan @ dan domain yang valid'),
        findsOneWidget,
      );

      // Isi email valid + password lemah -> ditolak oleh validasi kombinasi kuat
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'budi@notebook.test',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'lemah123',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Konfirmasi Password'),
        'lemah123',
      );

      await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Register'));
      await tester.tap(find.widgetWithText(ElevatedButton, 'Register'));
      await tester.pumpAndSettle();

      expect(
        find.text('Harus kombinasi huruf besar, kecil, angka, & simbol'),
        findsOneWidget,
      );
      expect(controller.isLoggedIn.value, isFalse);

      // Isi password kombinasi kuat -> bar penuh & registrasi berhasil (fallback lokal)
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'Kuat#1234',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Konfirmasi Password'),
        'Kuat#1234',
      );
      await tester.pumpAndSettle();
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, 1.0);

      await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Register'));
      await tester.tap(find.widgetWithText(ElevatedButton, 'Register'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      expect(controller.isLoggedIn.value, isTrue);
      expect(find.text('Tugas & Catatan Kelompok'), findsOneWidget);

      Get.toNamed('/materi');
      await tester.pumpAndSettle();

      expect(find.text('Materi Pertemuan 11 · Auth & Security'), findsOneWidget);
      expect(find.text('🎯 Capaian Pembelajaran'), findsOneWidget);
    },
  );

  test('AuthMiddleware mengarahkan ke /login saat belum login', () {
    final controller = AuthController();
    Get.put(controller);

    final middleware = AuthMiddleware();
    expect(middleware.redirect('/catatan')?.name, '/login');

    controller.isLoggedIn.value = true;
    expect(middleware.redirect('/catatan'), isNull);
  });

  test('AuthService menyisipkan header Authorization: Bearer token', () async {
    final mockClient = MockClient((request) async {
      expect(request.headers['Authorization'], 'Bearer secret-jwt-token');
      return http.Response(jsonEncode({'data': []}), 200);
    });

    final service = AuthService(client: mockClient);
    final result = await service.fetchProtectedEndpoint('secret-jwt-token');

    expect(result['statusCode'], 200);
    final sentHeaders = result['sentHeaders'] as Map<String, String>;
    expect(sentHeaders['Authorization'], 'Bearer secret-jwt-token');
  });

  testWidgets(
    'Laporan Progres menampilkan statistik selesai/belum dan TaskDetailPage dapat melampirkan bukti foto',
    (WidgetTester tester) async {
      final controller = AuthController();
      controller.isLoggedIn.value = true;
      controller.userEmail.value = AppConstants.demoEmail;
      Get.put(controller);

      await tester.pumpWidget(const MyApp(initialRoute: '/catatan'));
      await tester.pumpAndSettle();

      // Buka tab Laporan Progres
      await tester.tap(find.text('Laporan Progres'));
      await tester.pumpAndSettle();

      expect(find.text('Progres Penyelesaian Kelompok'), findsOneWidget);
      expect(find.text('Progres Setiap Anggota'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      expect(find.text('Belum Selesai'), findsOneWidget);

      // Kembali ke tab Tugas Kelompok dan buka detail tugas
      await tester.tap(find.text('Tugas Kelompok'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Implementasi Form Login & Validasi'));
      await tester.pumpAndSettle();

      expect(find.text('Detail Tugas & Bukti'), findsOneWidget);
      expect(find.text('Bukti Pengerjaan Tugas'), findsOneWidget);

      // Lampirkan snapshot kamera demo
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Snapshot Kamera'));
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(find.text('Hapus Bukti'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    },
  );
}
