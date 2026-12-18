import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/notes_controller.dart';
import '../models/tudoo_models.dart';
import '../services/proof_picker.dart';
import '../widgets/tudoo_ui.dart';
import 'views/task_form_dialog.dart';

/// 06B — Detail Tugas: Deskripsi, Priority, Deadline, Assignee, Checklist, & Attachment.
class TaskDetailPage extends StatefulWidget {
  final String taskId;

  const TaskDetailPage({super.key, required this.taskId});

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  final _noteCtrl = TextEditingController();
  final _checklistCtrl = TextEditingController();
  bool _isProcessing = false;

  Future<String> _getAddressFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
      'format': 'jsonv2',
      'lat': latitude.toString(),
      'lon': longitude.toString(),
      'addressdetails': '1',
      'accept-language': 'id',
      'zoom': '18',
    });

    final response = await http
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Layanan alamat gagal. Kode: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final alamat = data['display_name']?.toString();

    if (alamat == null || alamat.isEmpty) {
      return 'Alamat tidak ditemukan';
    }

    return alamat;
  }

  Future<void> _captureLocation(
    NotesController notes,
    GroupTaskItem task,
  ) async {
    setState(() => _isProcessing = true);

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        Get.snackbar(
          'GPS Tidak Aktif',
          'Aktifkan layanan lokasi pada perangkat atau browser.',
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(12),
        );
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.unableToDetermine) {
        Get.snackbar(
          'Izin Ditolak',
          'Aplikasi membutuhkan izin lokasi untuk mengambil GPS.',
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(12),
        );
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        Get.snackbar(
          'Izin Lokasi Ditolak',
          'Izin lokasi diblokir. Ubah izin lokasi melalui pengaturan browser atau perangkat.',
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(12),
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );

      String alamat;
      try {
        alamat = await _getAddressFromCoordinates(
          position.latitude,
          position.longitude,
        );
      } catch (e) {
        alamat = 'Alamat tidak dapat diperoleh. Koordinat tetap tersimpan.';
      }

      notes.attachProofLocation(
        task.id,
        latitude: position.latitude,
        longitude: position.longitude,
        alamat: alamat,
      );

      Get.snackbar(
        'Lokasi Tersimpan',
        'Koordinat dan alamat berhasil dilampirkan pada tugas.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
    } catch (e) {
      Get.snackbar(
        'Gagal Mengambil Lokasi',
        'Terjadi kesalahan: $e',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 5),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    _checklistCtrl.dispose();
    super.dispose();
  }

  Future<void> _attachFromPicker(
    NotesController notes,
    GroupTaskItem task, {
    required bool preferCamera,
  }) async {
    setState(() => _isProcessing = true);
    try {
      final base64Img = await pickProofImageBase64(preferCamera: preferCamera);
      if (base64Img == null || base64Img.isEmpty) {
        Get.snackbar(
          'Batal',
          'Tidak ada foto yang dipilih',
          snackPosition: SnackPosition.BOTTOM,
          margin: const EdgeInsets.all(12),
        );
        return;
      }
      notes.attachProof(
        task.id,
        base64Image: base64Img,
        catatan: _noteCtrl.text,
      );
      Get.snackbar(
        'Lampiran Tersimpan',
        'Bukti pengerjaan berhasil dilampirkan (+15 XP)',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _attachSnapshotDemo(
    NotesController notes,
    GroupTaskItem task,
  ) async {
    setState(() => _isProcessing = true);
    try {
      final base64Img = await generateDemoProofBase64(
        taskTitle: task.judul,
        memberName: task.penanggungJawab,
      );
      notes.attachProof(
        task.id,
        base64Image: base64Img,
        catatan: _noteCtrl.text.trim().isEmpty
            ? 'Snapshot kamera bukti pengerjaan'
            : _noteCtrl.text.trim(),
      );
      Get.snackbar(
        'Lampiran Tersimpan',
        'Snapshot foto bukti berhasil dilampirkan (+15 XP)',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _openZoomPreview(Uint8List bytes) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.black87,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            InteractiveViewer(
              minScale: 0.8,
              maxScale: 4.0,
              child: Center(child: Image.memory(bytes, fit: BoxFit.contain)),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton.filled(
                tooltip: 'Tutup pratinjau',
                onPressed: () => Get.back(),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addChecklist(NotesController notes, String taskId) {
    final text = _checklistCtrl.text.trim();
    if (text.isEmpty) return;
    notes.addChecklistItem(taskId, text);
    _checklistCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final notes = Get.find<NotesController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Tugas'),
        actions: [
          Obx(() {
            final task = notes.findTaskById(widget.taskId);
            if (task == null || !notes.canEditTasks) {
              return const SizedBox.shrink();
            }
            return IconButton(
              tooltip: 'Edit Tugas',
<<<<<<< HEAD
              onPressed: () =>
                  showTaskFormDialog(context, auth, notes, existingTask: task),
              icon: const Icon(Icons.edit_outlined),
=======
              onPressed: () => showTaskFormDialog(
                context,
                auth,
                notes,
                existingTask: task,
              ),
              icon: const Icon(Icons.edit_rounded),
>>>>>>> 29b4f5c (tambah fitur ganti tema dan welcome screen)
            );
          }),
        ],
      ),
      body: Obx(() {
        final task = notes.findTaskById(widget.taskId);
        if (task == null) {
          return const Center(child: Text('Tugas tidak ditemukan.'));
        }

        Uint8List? proofBytes;
        if (task.adaBukti) {
          try {
            proofBytes = base64Decode(task.buktiFotoBase64!);
          } catch (_) {
            proofBytes = null;
          }
        }

<<<<<<< HEAD
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            task.judul,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
=======
        final isHigh = task.prioritas == 'Tinggi';
        final width = MediaQuery.sizeOf(context).width;
        final pad = AppBreakpoints.pagePadding(width);

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: ListView(
              padding: EdgeInsets.all(pad),
              children: [
                // Header & Metadata
                TudooCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              task.judul,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
>>>>>>> 29b4f5c (tambah fitur ganti tema dan welcome screen)
                          ),
                          const SizedBox(width: AppSpacing.s12),
                          DropdownButton<TaskStatus>(
                            value: task.status,
                            underline: const SizedBox.shrink(),
                            items: TaskStatus.values
                                .map(
                                  (st) => DropdownMenuItem(
                                    value: st,
                                    child: Text(st.label),
                                  ),
                                )
                                .toList(),
                            onChanged: notes.canEditTasks
                                ? (val) {
                                    if (val != null) {
                                      notes.updateTaskStatus(task.id, val);
                                    }
                                  }
                                : null,
                          ),
                        ],
                      ),
                      if (task.deskripsi.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.s12),
                        Text(
                          task.deskripsi,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.s16),
                      Wrap(
                        spacing: AppSpacing.s8,
                        runSpacing: AppSpacing.s8,
                        children: [
                          TudooBadge(
                            label: task.penanggungJawab,
                            icon: Icons.person_rounded,
                          ),
                          isHigh
                              ? TudooBadge.danger(
                                  'Prioritas: ${task.prioritas}',
                                  icon: Icons.flag_rounded,
                                )
                              : TudooBadge(
                                  label: 'Prioritas: ${task.prioritas}',
                                  icon: Icons.flag_rounded,
                                ),
                          TudooBadge.info(
                            'Deadline: ${task.tenggat}',
                            icon: Icons.schedule_rounded,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
<<<<<<< HEAD
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.photo_camera_back_rounded,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Bukti Pengerjaan Tugas',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (proofBytes != null) ...[
                      GestureDetector(
                        onTap: () => _openZoomPreview(proofBytes!),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: double.infinity,
                            constraints: const BoxConstraints(maxHeight: 260),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: colorScheme.outlineVariant,
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Image.memory(proofBytes, fit: BoxFit.cover),
=======
                const SizedBox(height: AppSpacing.s16),

                // Checklist Sub-tugas
                TudooCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.fact_check_rounded,
                            color: AppTheme.primaryPurple,
                          ),
                          const SizedBox(width: AppSpacing.s8),
                          Expanded(
                            child: Text(
                              'Checklist (${task.checklistDoneCount}/${task.checklist.length})',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
>>>>>>> 29b4f5c (tambah fitur ganti tema dan welcome screen)
                          ),
                        ],
                      ),
<<<<<<< HEAD
                      const SizedBox(height: 10),
                      if (task.buktiCatatan != null &&
                          task.buktiCatatan!.isNotEmpty)
                        Text(
                          task.buktiCatatan!,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      if (task.buktiWaktu != null)
                        Text(
                          'Diunggah: ${task.buktiWaktu} · Ketuk foto untuk perbesar',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      const SizedBox(height: 12),
                    ] else ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 22,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest.withValues(
                            alpha: 0.6,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: colorScheme.outlineVariant),
                        ),
                        child: Column(
=======
                      const SizedBox(height: AppSpacing.s12),
                      if (notes.canEditTasks)
                        Row(
>>>>>>> 29b4f5c (tambah fitur ganti tema dan welcome screen)
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _checklistCtrl,
                                onSubmitted: (_) =>
                                    _addChecklist(notes, task.id),
                                decoration: const InputDecoration(
                                  hintText: 'Tambah item checklist...',
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s8),
                            IconButton.filled(
                              tooltip: 'Tambah checklist',
                              onPressed: () => _addChecklist(notes, task.id),
                              icon: const Icon(Icons.add_rounded),
                            ),
                          ],
                        ),
<<<<<<< HEAD
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                      controller: _noteCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Catatan Bukti (opsional)',
                        hintText: 'Contoh: Hasil running fitur di perangkat',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_isProcessing)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: () => _attachFromPicker(
                              notes,
                              task,
                              preferCamera: true,
                            ),
                            icon: const Icon(
                              Icons.camera_alt_rounded,
                              size: 18,
                            ),
                            label: const Text('Ambil Foto Kamera'),
=======
                      const SizedBox(height: AppSpacing.s8),
                      if (task.checklist.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.s8,
>>>>>>> 29b4f5c (tambah fitur ganti tema dan welcome screen)
                          ),
                          child: Text(
                            'Belum ada item checklist.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        )
                      else
                        ...task.checklist.map((item) {
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Checkbox(
                              value: item.isDone,
                              onChanged: notes.canEditTasks
                                  ? (_) => notes.toggleChecklistItem(
                                        task.id,
                                        item.id,
                                      )
                                  : null,
                            ),
                            title: Text(
                              item.title,
                              style: TextStyle(
                                decoration: item.isDone
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                            trailing: notes.canEditTasks
                                ? IconButton(
                                    tooltip: 'Hapus item checklist',
                                    onPressed: () => notes.removeChecklistItem(
                                      task.id,
                                      item.id,
                                    ),
                                    icon: const Icon(Icons.delete_outline_rounded),
                                  )
                                : null,
                          );
                        }),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),

                // Attachment / Bukti Pengerjaan
                TudooCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.attachment_rounded,
                            color: AppTheme.primaryPurple,
                          ),
                          const SizedBox(width: AppSpacing.s8),
                          Expanded(
                            child: Text(
                              'Lampiran & Bukti Pengerjaan',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      if (proofBytes != null) ...[
                        GestureDetector(
                          onTap: () => _openZoomPreview(proofBytes!),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.input),
                            child: Container(
                              width: double.infinity,
                              constraints: const BoxConstraints(maxHeight: 260),
                              child: Image.memory(
                                proofBytes,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s8),
                        if (task.buktiCatatan != null &&
                            task.buktiCatatan!.isNotEmpty)
                          Text(
                            task.buktiCatatan!,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        if (task.buktiWaktu != null)
                          Text(
                            'Diunggah: ${task.buktiWaktu} · Ketuk foto untuk perbesar',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        const SizedBox(height: AppSpacing.s12),
                      ] else ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.s20),
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(AppRadius.input),
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.add_a_photo_rounded,
                                size: 36,
                                color: AppTheme.primaryPurple,
                              ),
                              const SizedBox(height: AppSpacing.s8),
                              Text(
                                'Belum ada lampiran bukti',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              Text(
                                'Ambil foto kamera, pilih gambar, atau lampirkan snapshot.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s12),
                      ],
                      TextField(
                        controller: _noteCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Catatan Lampiran (opsional)',
                          hintText: 'Contoh: Hasil progres di perangkat',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      if (_isProcessing)
                        const Center(child: CircularProgressIndicator())
                      else
                        Wrap(
                          spacing: AppSpacing.s8,
                          runSpacing: AppSpacing.s8,
                          children: [
                            FilledButton.icon(
                              onPressed: () => _attachFromPicker(
                                notes,
                                task,
                                preferCamera: true,
                              ),
                              icon: const Icon(Icons.camera_alt_rounded),
                              label: const Text('Ambil Foto Kamera'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _attachFromPicker(
                                notes,
                                task,
                                preferCamera: false,
                              ),
                              icon: const Icon(Icons.photo_library_rounded),
                              label: const Text('Pilih Gambar'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _attachSnapshotDemo(notes, task),
                              icon: const Icon(Icons.document_scanner_rounded),
                              label: const Text('Snapshot Kamera'),
                            ),
                            if (proofBytes != null)
                              TextButton.icon(
                                onPressed: () => notes.removeProof(task.id),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppTheme.dangerInk,
                                ),
                                icon: const Icon(Icons.delete_rounded),
                                label: const Text('Hapus Bukti'),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
<<<<<<< HEAD
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Lokasi Pengerjaan',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (task.adaLokasi) ...[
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
                            const Text(
                              'Alamat Lokasi',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            Text(task.buktiAlamat ?? 'Alamat tidak tersedia'),
                            const SizedBox(height: 10),
                            Text(
                              'Latitude: ${task.buktiLatitude}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            Text(
                              'Longitude: ${task.buktiLongitude}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ] else
                      const Text(
                        'Belum ada lokasi pengerjaan yang dilampirkan.',
                      ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _isProcessing
                            ? null
                            : () => _captureLocation(notes, task),
                        icon: const Icon(Icons.my_location_rounded),
                        label: Text(
                          task.adaLokasi
                              ? 'Perbarui Lokasi'
                              : 'Ambil Lokasi Sekarang',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
=======
          ),
>>>>>>> 29b4f5c (tambah fitur ganti tema dan welcome screen)
        );
      }),
    );
  }
}
