import 'package:flutter/material.dart';

import '../config/app_constants.dart';
import '../widgets/group_members_card.dart';

/// Halaman Detail Materi Pertemuan 11 (01–08, Capaian Pembelajaran, & Rangkuman).
class MateriDetailPage extends StatelessWidget {
  const MateriDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Materi Pertemuan 11 · Auth & Security'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SectionCard(
                  badge: AppConstants.courseBadge,
                  title: AppConstants.topicTitle,
                  subtitle:
                      '${AppConstants.appTitle}\n${AppConstants.institutionInfo}',
                  child: const SizedBox.shrink(),
                ),
                const SizedBox(height: 12),
                const GroupMembersCard(),
                const SizedBox(height: 12),
                _SectionCard(
                  badge: 'Capaian',
                  title: '🎯 Capaian Pembelajaran',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: AppConstants.capaianPembelajaran
                        .map(
                          (item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 16,
                                  color: colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(child: Text(item)),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 12),
                const _SectionCard(
                  badge: 'Studi Kasus',
                  title: '📱 Melanjutkan Studi Kasus "Aplikasi Catatan"',
                  child: Text(
                    'Sekarang Daftar Catatan & Tugas Kelompok tidak boleh diakses sembarang orang — pengguna harus Login dulu (atau Register jika belum punya akun). API latihan menggunakan reqres.in yang menyediakan endpoint login dan register siap pakai.',
                  ),
                ),
                const SizedBox(height: 12),
                const _SectionCard(
                  badge: '01',
                  title: 'Alur Autentikasi Mobile',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pola startup aplikasi: cek apakah pengguna sudah pernah login (ada token tersimpan?) sebelum menentukan halaman pertama.',
                      ),
                      SizedBox(height: 8),
                      _CodeBlock(
                        code:
                            'App Dibuka -> Cek Token Tersimpan\n  -> Ada?    -> Daftar Catatan (/catatan)\n  -> Tidak?  -> Halaman Login (/login)\n\nLogin: memverifikasi akun yang sudah ada.\nRegister: membuat akun baru.\nKeduanya berakhir dengan menerima token dari server.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const _SectionCard(
                  badge: '02',
                  title: 'Form Login & Register',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bungkus form dengan Form + GlobalKey<FormState>, validasi email (@) dan password (minimal 6 karakter) sebelum dikirim ke server.',
                      ),
                      SizedBox(height: 8),
                      _CodeBlock(
                        code:
                            'final _formKey = GlobalKey<FormState>();\n'
                            'TextFormField(\n'
                            '  controller: emailController,\n'
                            '  validator: (v) => (v == null || !v.contains("@")) ? "Email tidak valid" : null,\n'
                            ');\n'
                            'TextFormField(\n'
                            '  controller: passwordController,\n'
                            '  obscureText: true,\n'
                            '  validator: (v) => (v == null || v.length < 6) ? "Minimal 6 karakter" : null,\n'
                            ');',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const _SectionCard(
                  badge: '03',
                  title: 'Autentikasi ke REST API (reqres.in)',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mengirim POST ke https://reqres.in/api/login. Akun contoh resmi: email eve.holt@reqres.in, password cityslicka. Beberapa endpoint reqres.in kini memerlukan header x-api-key.',
                      ),
                      SizedBox(height: 8),
                      _CodeBlock(
                        code:
                            'final response = await http.post(\n'
                            '  Uri.parse("https://reqres.in/api/login"),\n'
                            '  headers: {"Content-Type": "application/json"},\n'
                            '  body: jsonEncode({"email": email, "password": password}),\n'
                            ');',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const _SectionCard(
                  badge: '04',
                  title: 'JWT (JSON Web Token)',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'JWT terdiri dari 3 bagian: Header (jenis token & algoritma), Payload (data pengguna seperti id & email), dan Signature (tanda tangan digital anti-palsu).',
                      ),
                      SizedBox(height: 8),
                      _CodeBlock(
                        code:
                            'final response = await http.get(\n'
                            '  Uri.parse("https://reqres.in/api/catatan"),\n'
                            '  headers: {\n'
                            '    "Authorization": "Bearer \$token",\n'
                            '  },\n'
                            ');',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  badge: '05',
                  title: 'Secure Storage — Menyimpan Token dengan Aman',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Token login adalah data sensitif sehingga wajib disimpan terenkripsi dengan flutter_secure_storage, bukan GetStorage plain text.',
                      ),
                      const SizedBox(height: 10),
                      Table(
                        border: TableBorder.all(
                          color: colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        children: const [
                          TableRow(
                            children: [
                              _TableCell('Aspek', isHeader: true),
                              _TableCell('GetStorage', isHeader: true),
                              _TableCell('flutter_secure_storage', isHeader: true),
                            ],
                          ),
                          TableRow(
                            children: [
                              _TableCell('Enkripsi'),
                              _TableCell('Tidak (plain text)'),
                              _TableCell('Ya, terenkripsi'),
                            ],
                          ),
                          TableRow(
                            children: [
                              _TableCell('Kecepatan'),
                              _TableCell('Sangat cepat'),
                              _TableCell('Sedikit lebih lambat'),
                            ],
                          ),
                          TableRow(
                            children: [
                              _TableCell('Cocok untuk'),
                              _TableCell('Preferensi, status UI'),
                              _TableCell('Token, password, data sensitif'),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const _CodeBlock(
                        code:
                            'final storage = FlutterSecureStorage();\n'
                            'await storage.write(key: "token", value: token);\n'
                            'String? token = await storage.read(key: "token");\n'
                            'await storage.delete(key: "token");',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const _SectionCard(
                  badge: '06',
                  title: 'AuthController dengan GetX',
                  child: _CodeBlock(
                    code:
                        'class AuthController extends GetxController {\n'
                        '  final storage = FlutterSecureStorage();\n'
                        '  var isLoggedIn = false.obs;\n'
                        '  // login() -> simpan token -> Get.offAllNamed("/catatan")\n'
                        '  // logout() -> hapus token -> Get.offAllNamed("/login")\n'
                        '}',
                  ),
                ),
                const SizedBox(height: 12),
                const _SectionCard(
                  badge: '07',
                  title: 'Route Middleware — Melindungi Halaman',
                  child: _CodeBlock(
                    code:
                        'class AuthMiddleware extends GetMiddleware {\n'
                        '  @override\n'
                        '  RouteSettings? redirect(String? route) {\n'
                        '    bool sudahLogin = Get.find<AuthController>().isLoggedIn.value;\n'
                        '    return sudahLogin ? null : RouteSettings(name: "/login");\n'
                        '  }\n'
                        '}',
                  ),
                ),
                const SizedBox(height: 12),
                const _SectionCard(
                  badge: '08',
                  title: 'Contoh Lengkap: Alur Login Utuh (main.dart)',
                  child: _CodeBlock(
                    code:
                        'void main() async {\n'
                        '  await GetStorage.init();\n'
                        '  Get.put(AuthController());\n'
                        '  runApp(MyApp());\n'
                        '}\n\n'
                        'GetMaterialApp(\n'
                        '  initialRoute: "/splash",\n'
                        '  getPages: [\n'
                        '    GetPage(name: "/login", page: () => LoginPage()),\n'
                        '    GetPage(name: "/register", page: () => RegisterPage()),\n'
                        '    GetPage(\n'
                        '      name: "/catatan",\n'
                        '      page: () => DaftarCatatanPage(),\n'
                        '      binding: NotesBinding(),\n'
                        '      middlewares: [AuthMiddleware()],\n'
                        '    ),\n'
                        '  ],\n'
                        ')',
                  ),
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  badge: 'Ringkasan',
                  title: '📝 Rangkuman Pertemuan',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: AppConstants.rangkumanPertemuan
                        .map(
                          (item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('• '),
                                Expanded(child: Text(item)),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String badge;
  final String title;
  final String? subtitle;
  final Widget child;

  const _SectionCard({
    required this.badge,
    required this.title,
    this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                badge,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
            if (child is! SizedBox) ...[
              const SizedBox(height: 10),
              child,
            ],
          ],
        ),
      ),
    );
  }
}

class _CodeBlock extends StatelessWidget {
  final String code;

  const _CodeBlock({required this.code});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: SelectableText(
        code,
        style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5),
      ),
    );
  }
}

class _TableCell extends StatelessWidget {
  final String text;
  final bool isHeader;

  const _TableCell(this.text, {this.isHeader = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}

