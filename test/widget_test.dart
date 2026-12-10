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

      expect(find.text('Email tidak valid'), findsOneWidget);
      expect(find.text('Minimal 6 karakter'), findsOneWidget);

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

  testWidgets(
    'RegisterPage validasi form dan navigasi ke MateriDetailPage',
    (WidgetTester tester) async {
      Get.put(AuthController());

      await tester.pumpWidget(const MyApp(initialRoute: '/register'));
      await tester.pumpAndSettle();

      expect(find.text('Create a new account'), findsOneWidget);

      await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Register'));
      await tester.tap(find.widgetWithText(ElevatedButton, 'Register'));
      await tester.pumpAndSettle();

      expect(find.text('Nama wajib diisi'), findsOneWidget);
      expect(find.text('Email tidak valid'), findsOneWidget);
      expect(find.text('Minimal 6 karakter'), findsNWidgets(2));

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
}
