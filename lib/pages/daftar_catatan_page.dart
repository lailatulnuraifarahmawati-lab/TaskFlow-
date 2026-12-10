import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/notes_controller.dart';

/// Halaman Terlindungi (Poin 07: dilindungi AuthMiddleware & NotesBinding)
/// Menampilkan Manajemen Tugas & Catatan Kelompok serta inspeksi Token JWT & Secure Storage.
class DaftarCatatanPage extends StatelessWidget {
  const DaftarCatatanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final notes = Get.find<NotesController>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tugas & Catatan Kelompok'),
          actions: [
            IconButton(
              tooltip: 'Detail Materi Pertemuan 11',
              onPressed: () => Get.toNamed('/materi'),
              icon: const Icon(Icons.menu_book_rounded),
            ),
            Obx(
              () => IconButton(
                tooltip: 'Mode Gelap (GetStorage)',
                onPressed: auth.toggleTheme,
                icon: Icon(
                  auth.isDarkMode.value
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Logout',
              onPressed: () => _confirmLogout(auth),
              icon: const Icon(Icons.logout_rounded),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.checklist_rounded), text: 'Tugas Kelompok'),
              Tab(icon: Icon(Icons.verified_user_rounded), text: 'JWT & Keamanan'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _TasksTab(auth: auth, notes: notes),
            _SecurityTab(auth: auth, notes: notes),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showAddTaskDialog(context, auth, notes),
          icon: const Icon(Icons.add_task_rounded),
          label: const Text('Tambah Tugas'),
        ),
      ),
    );
  }

  void _confirmLogout(AuthController auth) {
    Get.dialog(
      AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text(
          'Token sesi akan dihapus dari FlutterSecureStorage dan Anda akan dikembalikan ke Halaman Login.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Get.back();
              auth.logout();
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showAddTaskDialog(
    BuildContext context,
    AuthController auth,
    NotesController notes,
  ) {
    final formKey = GlobalKey<FormState>();
    final judulCtrl = TextEditingController();
    final deskripsiCtrl = TextEditingController();
    final tenggatCtrl = TextEditingController(text: 'Minggu Ini');

    String selectedMember = auth.anggotaKelompok.isNotEmpty
        ? auth.anggotaKelompok.first.nama
        : 'Anggota Kelompok';
    String selectedPriority = 'Sedang';

    Get.dialog(
      StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Tambah Tugas Kelompok'),
            content: SizedBox(
              width: double.maxFinite,
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: judulCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Judul Tugas / Catatan',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Judul wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: deskripsiCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Deskripsi',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedMember,
                        decoration: const InputDecoration(
                          labelText: 'Penanggung Jawab',
                          border: OutlineInputBorder(),
                        ),
                        items: auth.anggotaKelompok
                            .map(
                              (m) => DropdownMenuItem(
                                value: m.nama,
                                child: Text(
                                  m.nama,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => selectedMember = val);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: selectedPriority,
                              decoration: const InputDecoration(
                                labelText: 'Prioritas',
                                border: OutlineInputBorder(),
                              ),
                              items: const ['Tinggi', 'Sedang', 'Rendah']
                                  .map(
                                    (p) => DropdownMenuItem(
                                      value: p,
                                      child: Text(p),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => selectedPriority = val);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: tenggatCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Tenggat',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    notes.addTask(
                      judul: judulCtrl.text,
                      deskripsi: deskripsiCtrl.text,
                      penanggungJawab: selectedMember,
                      prioritas: selectedPriority,
                      tenggat: tenggatCtrl.text,
                    );
                    Get.back();
                  }
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TasksTab extends StatelessWidget {
  final AuthController auth;
  final NotesController notes;

  const _TasksTab({required this.auth, required this.notes});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
      children: [
        Obx(() {
          final total = notes.tasks.length;
          final done = notes.completedCount;
          final progress = total == 0 ? 0.0 : done / total;
          return Card(
            color: colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.verified_rounded,
                        color: colorScheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Sesi Aktif: ${auth.userEmail.value}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Progres Tugas Kelompok: $done dari $total selesai',
                    style: TextStyle(color: colorScheme.onPrimaryContainer),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: progress,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 12),
        Obx(
          () => Wrap(
            spacing: 8,
            children: ['Semua', 'Proses', 'Selesai'].map((filter) {
              final selected = notes.selectedFilter.value == filter;
              return ChoiceChip(
                label: Text(filter),
                selected: selected,
                onSelected: (_) => notes.selectedFilter.value = filter,
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        Obx(() {
          final items = notes.filteredTasks;
          if (items.isEmpty) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text('Belum ada tugas pada filter ini.'),
              ),
            );
          }

          return Column(
            children: items.map((task) {
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: Checkbox(
                    value: task.selesai,
                    onChanged: (_) => notes.toggleTaskStatus(task.id),
                  ),
                  title: Text(
                    task.judul,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      decoration: task.selesai
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (task.deskripsi.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(task.deskripsi),
                      ],
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          _MetaTag(
                            icon: Icons.person_outline,
                            label: task.penanggungJawab,
                          ),
                          _MetaTag(
                            icon: Icons.flag_outlined,
                            label: task.prioritas,
                          ),
                          _MetaTag(
                            icon: Icons.schedule_outlined,
                            label: task.tenggat,
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () => notes.deleteTask(task.id),
                  ),
                ),
              );
            }).toList(),
          );
        }),
      ],
    );
  }
}

class _MetaTag extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaTag({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _SecurityTab extends StatelessWidget {
  final AuthController auth;
  final NotesController notes;

  const _SecurityTab({required this.auth, required this.notes});

  Map<String, String>? _tryDecodeJwt(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return null;

    String decodePart(String input) {
      final normalized = base64Url.normalize(input);
      return utf8.decode(base64Url.decode(normalized));
    }

    try {
      return {
        'header': decodePart(parts[0]),
        'payload': decodePart(parts[1]),
        'signature': parts[2],
      };
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
      children: [
        Obx(() {
          final currentToken = auth.token.value;
          final decodedJwt = _tryDecodeJwt(currentToken);

          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.enhanced_encryption, color: colorScheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '05 · Secure Storage (Terenkripsi)',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text('Token tersimpan di flutter_secure_storage:'),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SelectableText(
                      currentToken.isEmpty ? '(kosong)' : currentToken,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '04 · JWT (JSON Web Token) & Header Authorization:',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SelectableText(
                      'Authorization: Bearer $currentToken',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  ),
                  if (decodedJwt != null) ...[
                    const SizedBox(height: 10),
                    _JwtPartBox(title: 'Header', content: decodedJwt['header']!),
                    const SizedBox(height: 6),
                    _JwtPartBox(title: 'Payload', content: decodedJwt['payload']!),
                    const SizedBox(height: 6),
                    _JwtPartBox(
                      title: 'Signature',
                      content: decodedJwt['signature']!,
                    ),
                  ] else ...[
                    const SizedBox(height: 8),
                    Text(
                      'Catatan: Token reqres.in berbentuk token latihan ringkas ("$currentToken"). Pada sistem JWT penuh, token terdiri dari Header.Payload.Signature.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Uji Request API dengan Bearer Token',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Membaca token dari FlutterSecureStorage lalu mengirim GET request dengan header Authorization: Bearer <token>.',
                ),
                const SizedBox(height: 12),
                Obx(
                  () => FilledButton.icon(
                    onPressed: notes.isTestingApi.value
                        ? null
                        : notes.testProtectedRequest,
                    icon: notes.isTestingApi.value
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_rounded),
                    label: const Text('Kirim Request Terproteksi'),
                  ),
                ),
                const SizedBox(height: 12),
                Obx(() {
                  final res = notes.apiTestResult.value;
                  if (res == null) return const SizedBox.shrink();
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SelectableText(
                      const JsonEncoder.withIndent('  ').convert(res),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '07 · Proteksi Route Middleware Active',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Halaman /catatan dilindungi AuthMiddleware dan NotesBinding. Jika Anda menekan Logout, token dihapus dan akses ke /catatan otomatis dialihkan ke /login.',
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: auth.logout,
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Logout & Hapus Token Secure Storage'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _JwtPartBox extends StatelessWidget {
  final String title;
  final String content;

  const _JwtPartBox({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 2),
          SelectableText(
            content,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
          ),
        ],
      ),
    );
  }
}
