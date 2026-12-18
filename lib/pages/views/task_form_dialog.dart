import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_theme.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/notes_controller.dart';
import '../../models/tudoo_models.dart';
import '../../services/proof_picker.dart';

/// 06A — Dialog Tambah & Edit Tugas: Deskripsi, Priority, Deadline, Assignee, Checklist, Attachment.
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
  final checklistInputCtrl = TextEditingController();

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
  final checklistItems = List<TaskChecklistItem>.from(
    existingTask?.checklist ?? const [],
  );

  Get.dialog(
    StatefulBuilder(
      builder: (context, setState) {
        void addCheckItem() {
          final text = checklistInputCtrl.text.trim();
          if (text.isEmpty) return;
          setState(() {
            checklistItems.add(
              TaskChecklistItem(
                id: 'chk_${DateTime.now().microsecondsSinceEpoch}',
                title: text,
              ),
            );
            checklistInputCtrl.clear();
          });
        }

        return AlertDialog(
          title: Text(isEditing ? 'Edit Tugas' : 'Tambah Tugas Baru'),
          content: SizedBox(
            width: double.maxFinite,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: judulCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Judul Tugas',
                        prefixIcon: Icon(Icons.title_rounded),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Judul wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    TextFormField(
                      controller: deskripsiCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi',
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedMember,
                      decoration: const InputDecoration(
                        labelText: 'Assignee (Penanggung Jawab)',
                        prefixIcon: Icon(Icons.person_rounded),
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
                    const SizedBox(height: AppSpacing.s12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: selectedPriority,
                            decoration: const InputDecoration(
                              labelText: 'Prioritas',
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
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(
                          child: DropdownButtonFormField<TaskStatus>(
                            initialValue: selectedStatus,
                            decoration: const InputDecoration(
                              labelText: 'Status',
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
                    const SizedBox(height: AppSpacing.s12),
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
                        labelText: 'Deadline (Tanggal)',
                        suffixIcon: Icon(Icons.calendar_today_rounded),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    Text(
                      'Checklist (${checklistItems.length})',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: checklistInputCtrl,
                            onSubmitted: (_) => addCheckItem(),
                            decoration: const InputDecoration(
                              hintText: 'Tambah langkah sub-tugas...',
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        IconButton.filled(
                          tooltip: 'Tambah item checklist',
                          onPressed: addCheckItem,
                          icon: const Icon(Icons.add_rounded),
                        ),
                      ],
                    ),
                    if (checklistItems.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.s8),
                      ...checklistItems.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final item = entry.value;
                        return Row(
                          children: [
                            Checkbox(
                              value: item.isDone,
                              onChanged: (v) {
                                setState(() {
                                  checklistItems[idx] =
                                      item.copyWith(isDone: v == true);
                                });
                              },
                            ),
                            Expanded(child: Text(item.title)),
                            IconButton(
                              tooltip: 'Hapus item',
                              onPressed: () {
                                setState(() => checklistItems.removeAt(idx));
                              },
                              icon: const Icon(Icons.close_rounded, size: 18),
                            ),
                          ],
                        );
                      }),
                    ],
                    if (!isEditing) ...[
                      const SizedBox(height: AppSpacing.s12),
                      OutlinedButton.icon(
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
                              : Icons.attach_file_rounded,
                        ),
                        label: Text(
                          attachedProofBase64 != null
                              ? 'Lampiran Terpilih'
                              : 'Lampirkan Foto / Bukti (Opsional)',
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
                    final idx = notes.tasks.indexWhere(
                      (t) => t.id == existingTask.id,
                    );
                    if (idx != -1) {
                      notes.tasks[idx] = notes.tasks[idx].copyWith(
                        checklist: checklistItems,
                      );
                    }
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
                      checklist: checklistItems,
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
