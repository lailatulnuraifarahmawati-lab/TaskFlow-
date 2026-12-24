import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../config/app_constants.dart';
import '../controllers/auth_controller.dart';

/// Kartu informasi Anggota Kelompok yang tampil di Halaman Login dan dapat diubah.
class GroupMembersCard extends StatelessWidget {
  const GroupMembersCard({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.groups_rounded, color: colorScheme.primary, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Anggota Kelompok',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _showEditMembersDialog(context, auth),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Ubah'),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Obx(
              () => Column(
                children: auth.anggotaKelompok.asMap().entries.map((entry) {
                  final idx = entry.key + 1;
                  final member = entry.value;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 13,
                          backgroundColor: colorScheme.primaryContainer,
                          child: Text(
                            '$idx',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                member.nama,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                'NIM: ${member.nim} · ${member.peran}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditMembersDialog(BuildContext context, AuthController auth) {
    final nameCtrls = auth.anggotaKelompok
        .map((m) => TextEditingController(text: m.nama))
        .toList();
    final nimCtrls = auth.anggotaKelompok
        .map((m) => TextEditingController(text: m.nim))
        .toList();
    final roleCtrls = auth.anggotaKelompok
        .map((m) => TextEditingController(text: m.peran))
        .toList();

    Get.dialog(
      AlertDialog(
        title: const Text('Edit Anggota Kelompok'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(nameCtrls.length, (i) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Anggota ${i + 1}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: nameCtrls[i],
                        decoration: const InputDecoration(
                          labelText: 'Nama Lengkap',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: nimCtrls[i],
                              decoration: const InputDecoration(
                                labelText: 'NIM',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: roleCtrls[i],
                              decoration: const InputDecoration(
                                labelText: 'Peran',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              auth.resetAnggotaKelompok();
              Get.back();
            },
            child: const Text('Reset'),
          ),
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final updated = List.generate(nameCtrls.length, (i) {
                return AnggotaKelompok(
                  nama: nameCtrls[i].text.trim().isEmpty
                      ? 'Anggota ${i + 1}'
                      : nameCtrls[i].text.trim(),
                  nim: nimCtrls[i].text.trim().isEmpty
                      ? '-'
                      : nimCtrls[i].text.trim(),
                  peran: roleCtrls[i].text.trim().isEmpty
                      ? 'Anggota'
                      : roleCtrls[i].text.trim(),
                );
              });
              auth.updateAnggotaKelompok(updated);
              Get.back();
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}

