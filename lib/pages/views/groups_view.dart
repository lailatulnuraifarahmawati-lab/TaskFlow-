import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_theme.dart';
import '../../controllers/notes_controller.dart';
import '../../widgets/tudoo_ui.dart';

/// 08 — Groups: Daftar grup, buat grup baru, dan gabung via kode/link undangan.
class GroupsView extends StatelessWidget {
  final NotesController notes;
  final VoidCallback onOpenGroupDashboard;
  final VoidCallback onOpenMembers;

  const GroupsView({
    super.key,
    required this.notes,
    required this.onOpenGroupDashboard,
    required this.onOpenMembers,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final pad = AppBreakpoints.pagePadding(width);

    return Obx(() {
      final active = notes.activeGroup;
      final groups = notes.groups;

      return ListView(
        padding: EdgeInsets.fromLTRB(pad, pad, pad, 96),
        children: [
          Wrap(
            spacing: AppSpacing.s12,
            runSpacing: AppSpacing.s8,
            children: [
              FilledButton.icon(
                onPressed: () => _showCreateGroupDialog(context),
                icon: const Icon(Icons.group_add_rounded),
                label: const Text('Buat Grup Baru'),
              ),
              OutlinedButton.icon(
                onPressed: () => _showJoinGroupDialog(context),
                icon: const Icon(Icons.link_rounded),
                label: const Text('Gabung Kode / Link'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          if (active != null) ...[
            TudooCard(
              color: AppTheme.softLavender,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.workspaces_rounded,
                        color: AppTheme.darkPurple,
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      Expanded(
                        child: Text(
                          active.nama,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(color: AppTheme.darkPurple),
                        ),
                      ),
                      TudooBadge(
                        label: 'Aktif · ${active.id}',
                        backgroundColor: AppTheme.white,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  Text(active.deskripsi),
                  const SizedBox(height: AppSpacing.s16),
                  Wrap(
                    spacing: AppSpacing.s8,
                    runSpacing: AppSpacing.s8,
                    children: [
                      FilledButton.icon(
                        onPressed: onOpenGroupDashboard,
                        icon: const Icon(Icons.analytics_rounded),
                        label: const Text('Group Dashboard'),
                      ),
                      OutlinedButton.icon(
                        onPressed: onOpenMembers,
                        icon: const Icon(Icons.people_alt_rounded),
                        label: Text('Members (${active.members.length})'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s20),
          ],
          TudooSectionHeader(
            title: 'Daftar Grup (${groups.length})',
            subtitle: 'Pilih grup untuk berpindah ruang kerja.',
          ),
          const SizedBox(height: AppSpacing.s12),
          ...groups.map((group) {
            final isActive = group.id == active?.id;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s12),
              child: TudooCard(
                onTap: () => notes.switchGroup(group.id),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: isActive
                          ? AppTheme.primaryPurple
                          : AppTheme.softLavender,
                      child: Icon(
                        Icons.folder_shared_rounded,
                        color:
                            isActive ? AppTheme.white : AppTheme.primaryPurple,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            group.nama,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Text(
                            'ID: ${group.id} · ${group.members.length} anggota · ${group.rawTasks.length} tugas',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (isActive)
                      TudooBadge.success('Aktif', icon: Icons.check_rounded)
                    else
                      TextButton(
                        onPressed: () => notes.switchGroup(group.id),
                        child: const Text('Pindah'),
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

  void _showCreateGroupDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('Buat Grup Baru'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Grup',
                  prefixIcon: Icon(Icons.groups_rounded),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: AppSpacing.s12),
              TextFormField(
                controller: descCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi Singkat',
                  prefixIcon: Icon(Icons.notes_rounded),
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
                  'Grup Dibuat',
                  'ID: ${created.id} · Kode: ${created.inviteCode} (+15 XP)',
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
        title: const Text('Gabung Grup'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Masukkan Group ID (contoh: TD-1001), Kode Undangan (INV-XXXX), atau Link Undangan.',
            ),
            const SizedBox(height: AppSpacing.s12),
            TextField(
              controller: codeCtrl,
              decoration: const InputDecoration(
                labelText: 'Kode / Link Undangan',
                hintText: 'TD-2026 atau https://tudoo.app/join/INV-2026',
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
                  'Gunakan format TD-XXXX, INV-XXXX, atau link undangan TUDOO.',
                  snackPosition: SnackPosition.BOTTOM,
                  margin: const EdgeInsets.all(12),
                );
                return;
              }
              Get.back();
              Get.snackbar(
                'Berhasil Bergabung',
                'Sekarang aktif di ${joined.nama} (${joined.id}) (+15 XP)',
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
}
