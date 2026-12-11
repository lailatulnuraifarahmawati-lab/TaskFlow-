import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/notes_controller.dart';
import '../../models/taskflow_models.dart';
import '../../services/proof_picker.dart';

/// Dialog Tambah & Edit Tugas Kelompok dengan DatePicker, Status, dan Bukti Foto (Modul D).
void showTaskFormDialog(
  BuildContext context,
  AuthController auth,
  NotesController notes, {
  GroupTaskItem? existingTask,
}) {
  final isEditing = existingTask != null;
  final formKey = GlobalKey<FormState>();
  final judulCtrl = TextEditingController(text: existingTask?.judul ?? '');
  final deskripsiCtrl = TextEditingController(
    text: existingTask?.deskripsi ?? '',
  );
  final tenggatCtrl = TextEditingController(
    text: existingTask?.tenggat ??
        NotesController.formatShortDate(
          DateTime.now().add(const Duration(days: 2)),
        ),
  );

  final memberNames = notes.activeMembers.map((m) => m.nama).toList();
  String selectedMember = existingTask != null
      ? existingTask.penanggungJawab
      : (memberNames.isNotEmpty ? memberNames.first : 'Anggota Kelompok');
  if (!memberNames.contains(selectedMember)) {
    memberNames.insert(0, selectedMember);
  }

  String selectedPriority = existingTask?.prioritas ?? 'Sedang';
  TaskStatus selectedStatus = existingTask?.status ?? TaskStatus.todo;
  DateTime? selectedDueDate = existingTask?.dueDate ??
      DateTime.now().add(const Duration(days: 2));
  String? attachedProofBase64;

  Get.dialog(
    StatefulBuilder(
      builder: (context, setState) {
        return AlertDialog(
          title: Text(
            isEditing ? 'Edit Tugas Kelompok' : 'Tambah Tugas Kelompok',
          ),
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
                      items: memberNames
                          .map(
                            (name) => DropdownMenuItem(
                              value: name,
                              child: Text(
                                name,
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
                          child: DropdownButtonFormField<TaskStatus>(
                            initialValue: selectedStatus,
                            decoration: const InputDecoration(
                              labelText: 'Status',
                              border: OutlineInputBorder(),
                            ),
                            items: TaskStatus.values
                                .map(
                                  (st) => DropdownMenuItem(
                                    value: st,
                                    child: Text(st.label),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => selectedStatus = val);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: tenggatCtrl,
                      readOnly: true,
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDueDate ?? DateTime.now(),
                          firstDate: DateTime(2024),
                          lastDate: DateTime(2032),
                        );
                        if (picked != null) {
                          setState(() {
                            selectedDueDate = picked;
                            tenggatCtrl.text =
                                NotesController.formatShortDate(picked);
                          });
                        }
                      },
                      decoration: const InputDecoration(
                        labelText: 'Tenggat Waktu (Tanggal)',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today_rounded),
                      ),
                    ),
                    if (!isEditing) ...[
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await pickProofImageBase64(
                              preferCamera: true,
                            );
                            if (picked != null && picked.isNotEmpty) {
                              setState(() => attachedProofBase64 = picked);
                            }
                          },
                          icon: Icon(
                            attachedProofBase64 != null
                                ? Icons.check_circle_rounded
                                : Icons.add_a_photo_outlined,
                            size: 18,
                          ),
                          label: Text(
                            attachedProofBase64 != null
                                ? 'Foto Bukti Terlampir'
                                : 'Lampirkan Foto Bukti (Opsional)',
                          ),
                        ),
                      ),
                    ],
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
                  if (isEditing) {
                    notes.editTask(
                      existingTask.id,
                      judul: judulCtrl.text,
                      deskripsi: deskripsiCtrl.text,
                      penanggungJawab: selectedMember,
                      prioritas: selectedPriority,
                      tenggat: tenggatCtrl.text,
                      dueDate: selectedDueDate,
                      status: selectedStatus,
                    );
                  } else {
                    notes.addTask(
                      judul: judulCtrl.text,
                      deskripsi: deskripsiCtrl.text,
                      penanggungJawab: selectedMember,
                      prioritas: selectedPriority,
                      tenggat: tenggatCtrl.text,
                      dueDate: selectedDueDate,
                      status: selectedStatus,
                      buktiFotoBase64: attachedProofBase64,
                    );
                  }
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
