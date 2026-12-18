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

import 'package:tudoo/config/app_constants.dart';
import 'package:tudoo/controllers/auth_controller.dart';
import 'package:tudoo/main.dart';
import 'package:tudoo/middleware/auth_middleware.dart';
import 'package:tudoo/services/auth_service.dart';
import 'package:tudoo/widgets/flo_mascot.dart';
import 'package:tudoo/widgets/password_strength_meter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('tudoo_test_');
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
    '01 WelcomePage: Flo menyapa, 3 langkah, lalu ke halaman Login; ditandai sudah dilihat',
    (WidgetTester tester) async {
      final controller = AuthController();
      Get.put(controller);
      expect(controller.hasSeenWelcome, isFalse);

      await tester.pumpWidget(const MyApp(initialRoute: '/welcome'));
      await tester.pump(const Duration(milliseconds: 400));

      // Langkah 1: sapaan Flo.
      expect(find.byType(FloMascot), findsOneWidget);
      expect(find.textContaining('Halo, aku Flo'), findsOneWidget);
      expect(find.text('Lewati'), findsOneWidget);
      // Muncul sekali: langsung ditandai begitu layar dibuka.
      expect(controller.hasSeenWelcome, isTrue);

      // Langkah 2 dan 3.
      await tester.tap(find.text('Lanjut'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.textContaining('papan Kanban'), findsOneWidget);

      await tester.tap(find.text('Lanjut'));
      await tester.pump(const Duration(milliseconds: 400));
      // Welcome tidak punya tombol Login/Daftar, hanya satu tombol lanjut.
      expect(find.text('Masuk ke Akun'), findsNothing);
      expect(find.text('Aku Sudah Punya Akun'), findsNothing);
      expect(find.text('Ayo Mulai'), findsOneWidget);

      await tester.tap(find.text('Ayo Mulai'));
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('Sign in to your account'), findsOneWidget);
    },
  );

  testWidgets(
    '01 WelcomePage bisa dilewati langsung ke Login lewat tombol Lewati',
    (WidgetTester tester) async {
      Get.put(AuthController());

      await tester.pumpWidget(const MyApp(initialRoute: '/welcome'));
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.text('Lewati'));
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.text('Sign in to your account'), findsOneWidget);
    },
  );

  test('Welcome hanya sekali: setelah dilihat, startup langsung ke Login', () {
    final controller = AuthController();
    Get.put(controller);

    expect(controller.hasSeenWelcome, isFalse);
    controller.markWelcomeSeen();
    expect(controller.hasSeenWelcome, isTrue);
  });

  testWidgets(
    '02 LoginPage menampilkan validasi form, Lupa Password, dan link Register',
    (WidgetTester tester) async {
      Get.put(AuthController());

      await tester.pumpWidget(const MyApp(initialRoute: '/login'));
      await tester.pumpAndSettle();

      expect(find.text('Login'), findsOneWidget);
      expect(find.text('Lupa Password?'), findsOneWidget);
      // Maskot hanya di Welcome, tidak di Login.
      expect(find.byType(FloMascot), findsNothing);
      expect(find.byType(Image), findsNothing);
      expect(find.byTooltip('Tema gelap'), findsOneWidget);

      // Buka dialog Lupa Password
      await tester.ensureVisible(find.text('Lupa Password?'));
      await tester.tap(find.text('Lupa Password?'));
      await tester.pumpAndSettle();
      expect(find.text('Lupa Password'), findsOneWidget);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      // Submit kosong -> validasi email & password muncul
      await tester.ensureVisible(find.text('Sign In'));
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Email wajib diisi'), findsOneWidget);
      expect(find.text('Minimal 6 karakter'), findsOneWidget);

      // Pindah ke halaman Register
      await tester.ensureVisible(find.text('Register'));
      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();

      expect(find.text('Create a new account'), findsOneWidget);
    },
  );

  testWidgets(
    '02->04 Login berhasil menyimpan token ke FlutterSecureStorage dan membuka Dashboard XP/Streak',
    (WidgetTester tester) async {
      final mockClient = MockClient((request) async {
        expect(request.url.toString(), 'https://reqres.in/api/login');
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
      await tester.pump();
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(milliseconds: 300));

      expect(controller.isLoggedIn.value, isTrue);
      expect(
        await controller.storage.read(key: AppConstants.secureTokenKey),
        'QpwL5tke4Pnpja7X4',
      );
      expect(find.text('Total XP'), findsOneWidget);
      expect(find.text('Misi Harian'), findsOneWidget);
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
    '02->03 RegisterPage memvalidasi password kuat dan mengarahkan ke ProfileSetupPage',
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

      expect(find.byType(KnitPasswordStrengthMeter), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nama Lengkap'),
        'Budi Santoso',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'budi@tudoo.app',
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

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'Kuat#1234',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Konfirmasi Password'),
        'Kuat#1234',
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Register'));
      await tester.tap(find.widgetWithText(ElevatedButton, 'Register'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      expect(find.text('Setup Profil'), findsOneWidget);
      expect(find.text('Pilih Avatar'), findsOneWidget);

      await tester.ensureVisible(find.text('Simpan & Masuk ke TUDOO'));
      await tester.tap(find.text('Simpan & Masuk ke TUDOO'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Misi Harian'), findsOneWidget);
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
  });

  testWidgets(
    '05–13 Desktop workspace: 4-kolom Kanban, Checklist & Lampiran TaskDetail, Group Dashboard, Members, Rewards, dan Settings',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 860);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final controller = AuthController();
      controller.isLoggedIn.value = true;
      controller.userEmail.value = AppConstants.demoEmail;
      Get.put(controller);

      await tester.pumpWidget(const MyApp(initialRoute: '/catatan'));
      await tester.pump(const Duration(milliseconds: 400));

      // 10: Kanban Board 4 kolom (To Do, In Progress, Review, Done)
      await tester.tap(find.text('Kanban Board'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('To Do'), findsOneWidget);
      expect(find.text('In Progress'), findsOneWidget);
      expect(find.text('Review'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);

      // 09: Group Dashboard
      await tester.tap(find.text('Group Dashboard'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Progress Grup'), findsOneWidget);
      expect(find.text('Shortcut Board & Aksi'), findsOneWidget);

      // 11: Members
      await tester.tap(find.text('Members'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Undang via WhatsApp'), findsOneWidget);

      // 12: Rewards
      await tester.tap(find.textContaining('Rewards'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('XP Terkumpul'), findsOneWidget);
      expect(find.textContaining('Achievement'), findsOneWidget);

      // 13: Settings & Reduce Motion
      await tester.tap(find.text('Settings'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Preferensi & Aksesibilitas'), findsOneWidget);
      expect(find.text('Kurangi Animasi (Reduce Motion)'), findsOneWidget);
      expect(find.text('Mode Gelap'), findsOneWidget);
      // Bagian token/uji koneksi sudah dihapus; Logout tetap tersedia
      // (di bar atas dan di Settings).
      expect(find.text('Keamanan Sesi & Akun'), findsNothing);
      expect(find.text('Uji Koneksi API'), findsNothing);
      expect(find.text('Logout'), findsWidgets);

      // 05 & 06: My Tasks -> TaskDetailPage (Checklist & Attachment)
      await tester.tap(find.text('My Tasks'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Susun Rencana Proyek Mingguan'));
      await tester.pumpAndSettle();

      expect(find.text('Detail Tugas'), findsOneWidget);
      expect(find.textContaining('Checklist ('), findsOneWidget);
      expect(find.text('Lampiran & Bukti Pengerjaan'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Snapshot Kamera'));
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pumpAndSettle();
      expect(find.text('Hapus Bukti'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    },
  );

  testWidgets(
    'Compact 320px viewport renders Dashboard cleanly without overflow',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final controller = AuthController();
      controller.isLoggedIn.value = true;
      controller.userEmail.value = AppConstants.demoEmail;
      Get.put(controller);

      await tester.pumpWidget(const MyApp(initialRoute: '/catatan'));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Misi Harian'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
