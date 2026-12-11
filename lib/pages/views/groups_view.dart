import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../config/app_theme.dart';
import '../../controllers/notes_controller.dart';
import '../../models/taskflow_models.dart';
import '../../services/external_share.dart';

/// Manajemen Kelompok: buat kelompok, Group ID otomatis, kode/link undangan,
/// undang via WhatsApp, gabung kelompok, kelola anggota & hak akses, dan pindah kelompok (Modul B).
class GroupsView extends StatelessWidget {
  final NotesController notes;

  const GroupsView({super.key, required this.notes});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Obx(() {
      final active = notes.activeGroup;
      final groups = notes.groups;

      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
        children: [
          // Aksi cepat buat / gabung kelompok
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: () => _showCreateGroupDialog(context),
                icon: const Icon(Icons.group_add_rounded),
                label: const Text('Buat Kelompok Baru'),
              ),
              OutlinedButton.icon(
                onPressed: () => _showJoinGroupDialog(context),
                icon: const Icon(Icons.link_rounded),
                label: const Text('Gabung via Kode / Link'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (active != null) ...[
            // Kartu Group ID & Undangan WhatsApp
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.qr_code_2_rounded, color: colorScheme.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            active.nama,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Chip(
                          label: Text('ID: ${active.id}'),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(active.deskripsi),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kode Undangan: ${active.inviteCode}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontFamily: 'monospace',
                            ),
                          ),
                          const SizedBox(height: 4),
                          SelectableText(
                            active.inviteLink,
                            style: const TextStyle(
                              fontSize: 12,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: () => _shareWhatsApp(active),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF1F7A4C),
                          ),
                          icon: const Icon(Icons.chat_rounded, size: 18),
                          label: const Text('Undang via WhatsApp'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(text: active.inviteLink),
                            );
                            Get.snackbar(
                              'Link Disalin',
                              active.inviteLink,
                              snackPosition: SnackPosition.BOTTOM,
                              margin: const EdgeInsets.all(12),
                            );
                          },
                          icon: const Icon(Icons.copy_rounded, size: 18),
                          label: const Text('Salin Link'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(text: active.inviteCode),
                            );
                            Get.snackbar(
                              'Kode Disalin',
                              active.inviteCode,
                              snackPosition: SnackPosition.BOTTOM,
                              margin: const EdgeInsets.all(12),
                            );
                          },
                          icon: const Icon(Icons.tag_rounded, size: 18),
                          label: const Text('Salin Kode'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Daftar Anggota & Hak Akses Kelompok
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Anggota & Hak Akses (${active.members.length})',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => _showAddMemberDialog(context),
                          icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                          label: const Text('Tambah'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...active.members.map((member) {
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: colorScheme.primaryContainer,
                          child: Text(
                            member.nama.isNotEmpty
                                ? member.nama[0].toUpperCase()
                                : '?',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                        title: Text(
                          member.nama,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text('${member.peran} · NIM ${member.nim}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            DropdownButton<GroupAccessRole>(
                              value: member.akses,
                              underline: const SizedBox.shrink(),
                              items: GroupAccessRole.values
                                  .map(
                                    (role) => DropdownMenuItem(
                                      value: role,
                                      child: Text(
                                        role.label,
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  notes.updateMemberAccess(member.id, val);
                                }
                              },
                            ),
                            if (active.members.length > 1)
                              IconButton(
                                tooltip: 'Keluarkan anggota',
                                onPressed: () => notes.removeMember(member.id),
                                icon: const Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: AppTheme.danger,
                                ),
                              ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Daftar Semua Kelompok (Berpindah Kelompok)
          Text(
            'Daftar Kelompok Anda (${groups.length})',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...groups.map((group) {
            final isActive = group.id == active?.id;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                onTap: () => notes.switchGroup(group.id),
                leading: CircleAvatar(
                  backgroundColor: isActive
                      ? colorScheme.primary
                      : colorScheme.surfaceContainerHighest,
                  child: Icon(
                    Icons.folder_shared_rounded,
                    color: isActive ? Colors.white : colorScheme.onSurfaceVariant,
                  ),
                ),
                title: Text(
                  group.nama,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  'ID: ${group.id} · ${group.members.length} anggota · ${group.rawTasks.length} tugas',
                ),
                trailing: isActive
                    ? Chip(
                        label: const Text('Aktif'),
                        backgroundColor: colorScheme.primaryContainer,
                      )
                    : TextButton(
                        onPressed: () => notes.switchGroup(group.id),
                        child: const Text('Pindah'),
                      ),
              ),
            );
          }),
        ],
      );
    });
  }

  Future<void> _shareWhatsApp(TaskGroup group) async {
    final text =
        'Halo! Yuk gabung ke kelompok "${group.nama}" di TaskFlow.\n'
        'Group ID: ${group.id}\n'
        'Kode Undangan: ${group.inviteCode}\n'
        'Link: ${group.inviteLink}';
    await Clipboard.setData(ClipboardData(text: text));
    final waUrl = 'https://wa.me/?text=${Uri.encodeComponent(text)}';
    await openExternalUrl(waUrl);
    Get.snackbar(
      'Undangan Siap Dibagikan',
      'Pesan undangan disalin & membuka WhatsApp',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
    );
  }

  void _showCreateGroupDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('Buat Kelompok Baru'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Kelompok',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: descCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi Singkat',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final created = notes.createGroup(
                  nama: nameCtrl.text,
                  deskripsi: descCtrl.text,
                );
                Get.back();
                Get.snackbar(
                  'Kelompok Dibuat',
                  'Group ID: ${created.id} · Kode: ${created.inviteCode}',
                  snackPosition: SnackPosition.BOTTOM,
                  margin: const EdgeInsets.all(12),
                );
              }
            },
            child: const Text('Buat'),
          ),
        ],
      ),
    );
  }

  void _showJoinGroupDialog(BuildContext context) {
    final codeCtrl = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('Gabung Kelompok'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Masukkan Group ID (contoh: TF-1101), Kode Undangan (INV-XXXX), atau Link Undangan.',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: codeCtrl,
              decoration: const InputDecoration(
                labelText: 'Kode / Link Undangan',
                hintText: 'TF-2026 atau https://taskflow.app/join/INV-2026',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              final joined = notes.joinGroupByCodeOrLink(codeCtrl.text);
              if (joined == null) {
                Get.snackbar(
                  'Kode Tidak Valid',
                  'Gunakan format TF-XXXX, INV-XXXX, atau link undangan TaskFlow.',
                  snackPosition: SnackPosition.BOTTOM,
                  margin: const EdgeInsets.all(12),
                );
                return;
              }
              Get.back();
              Get.snackbar(
                'Konfirmasi Keanggotaan Berhasil',
                'Sekarang aktif di ${joined.nama} (${joined.id})',
                snackPosition: SnackPosition.BOTTOM,
                margin: const EdgeInsets.all(12),
              );
            },
            child: const Text('Gabung'),
          ),
        ],
      ),
    );
  }

  void _showAddMemberDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final namaCtrl = TextEditingController();
    final nimCtrl = TextEditingController();
    final peranCtrl = TextEditingController(text: 'Anggota');
    var access = GroupAccessRole.editor;

    Get.dialog(
      StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Tambah Anggota Kelompok'),
            content: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: namaCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama Anggota',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Nama wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: nimCtrl,
                      decoration: const InputDecoration(
                        labelText: 'NIM / ID',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: peranCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Peran',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<GroupAccessRole>(
                      initialValue: access,
                      decoration: const InputDecoration(
                        labelText: 'Hak Akses',
                        border: OutlineInputBorder(),
                      ),
                      items: GroupAccessRole.values
                          .map(
                            (r) => DropdownMenuItem(
                              value: r,
                              child: Text(r.label),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => access = v);
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Get.back(), child: const Text('Batal')),
              FilledButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    notes.addMember(
                      nama: namaCtrl.text,
                      nim: nimCtrl.text,
                      peran: peranCtrl.text,
                      akses: access,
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
