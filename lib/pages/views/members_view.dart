import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../config/app_theme.dart';
import '../../controllers/notes_controller.dart';
import '../../models/tudoo_models.dart';
import '../../services/external_share.dart';
import '../../widgets/tudoo_ui.dart';

/// 11 — Members: Role, Kontribusi Anggota, dan Undangan Grup.
class MembersView extends StatelessWidget {
  final NotesController notes;

  const MembersView({super.key, required this.notes});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final pad = AppBreakpoints.pagePadding(width);

    return Obx(() {
      final active = notes.activeGroup;
      if (active == null) {
        return const Center(child: Text('Belum ada grup aktif.'));
      }

      final reports = notes.memberProgressReports(
        active.members.map((m) => m.toAnggotaKelompok()).toList(),
      );
      final reportByName = {for (final r in reports) r.nama: r};

      return ListView(
        padding: EdgeInsets.fromLTRB(pad, pad, pad, 96),
        children: [
          // Kartu Undangan
          TudooCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.qr_code_2_rounded,
                      color: AppTheme.primaryPurple,
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    Expanded(
                      child: Text(
                        'Undangan Grup · ${active.nama}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    TudooBadge(label: active.id),
                  ],
                ),
                const SizedBox(height: AppSpacing.s12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.s12),
                  decoration: BoxDecoration(
                    color: AppTheme.softLavender,
                    borderRadius: BorderRadius.circular(AppRadius.input),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kode Undangan: ${active.inviteCode}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.darkPurple,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      SelectableText(
                        active.inviteLink,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.text,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s12),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _shareWhatsApp(active),
                      icon: const Icon(Icons.share_rounded),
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
                      icon: const Icon(Icons.copy_rounded),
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
                      icon: const Icon(Icons.tag_rounded),
                      label: const Text('Salin Kode'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s16),

          // Header Anggota & Kontribusi
          TudooSectionHeader(
            title: 'Anggota & Kontribusi (${active.members.length})',
            subtitle: 'Atur hak akses dan pantau kontribusi tugas tiap anggota.',
            trailing: FilledButton.icon(
              onPressed: () => _showAddMemberDialog(context),
              icon: const Icon(Icons.person_add_rounded),
              label: const Text('Tambah'),
            ),
          ),
          const SizedBox(height: AppSpacing.s12),

          ...active.members.map((member) {
            final contrib = reportByName[member.nama];
            final done = contrib?.selesai ?? 0;
            final total = contrib?.total ?? 0;
            final ratio = contrib?.rasio ?? 0.0;
            final percent = contrib?.persen ?? 0;

            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s12),
              child: TudooCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppTheme.softLavender,
                          child: Text(
                            member.nama.isNotEmpty
                                ? member.nama[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppTheme.darkPurple,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                member.nama,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                '${member.peran} · ${member.nim}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        DropdownButton<GroupAccessRole>(
                          value: member.akses,
                          underline: const SizedBox.shrink(),
                          items: GroupAccessRole.values
                              .map(
                                (role) => DropdownMenuItem(
                                  value: role,
                                  child: Text(role.label),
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
                              color: AppTheme.dangerInk,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 7,
                              backgroundColor: AppTheme.softLavender,
                              valueColor: const AlwaysStoppedAnimation(
                                AppTheme.success,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s12),
                        Text(
                          'Kontribusi: $done/$total ($percent%)',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ],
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
        'Halo! Yuk gabung ke kelompok "${group.nama}" di TUDOO.\n'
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

  void _showAddMemberDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final namaCtrl = TextEditingController();
    final idCtrl = TextEditingController();
    final peranCtrl = TextEditingController(text: 'Anggota');
    var access = GroupAccessRole.editor;

    Get.dialog(
      StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Tambah Anggota'),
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
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Nama wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    TextFormField(
                      controller: idCtrl,
                      decoration: const InputDecoration(
                        labelText: 'ID Anggota',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    TextFormField(
                      controller: peranCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Peran',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    DropdownButtonFormField<GroupAccessRole>(
                      initialValue: access,
                      decoration: const InputDecoration(
                        labelText: 'Role / Hak Akses',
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
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    notes.addMember(
                      nama: namaCtrl.text,
                      nim: idCtrl.text,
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
