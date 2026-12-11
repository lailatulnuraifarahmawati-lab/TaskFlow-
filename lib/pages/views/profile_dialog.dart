import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';

/// Dialog Pengelolaan Profil Pengguna (Modul A).
void showUserProfileDialog(BuildContext context, AuthController auth) {
  final profile = auth.userProfile.value;
  final nameCtrl = TextEditingController(text: profile.fullName);
  final roleCtrl = TextEditingController(text: profile.roleTitle);
  final bioCtrl = TextEditingController(text: profile.bio);
  final formKey = GlobalKey<FormState>();

  Get.dialog(
    AlertDialog(
      title: const Text('Profil Pengguna'),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor:
                      Theme.of(context).colorScheme.primaryContainer,
                  child: Text(
                    profile.fullName.isNotEmpty
                        ? profile.fullName[0].toUpperCase()
                        : 'U',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  auth.userEmail.value.isEmpty
                      ? 'Belum login'
                      : auth.userEmail.value,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Lengkap',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: roleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Peran / Jabatan',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: bioCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Bio Singkat',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Get.back(), child: const Text('Tutup')),
        FilledButton(
          onPressed: () {
            if (formKey.currentState!.validate()) {
              auth.updateProfile(
                fullName: nameCtrl.text,
                roleTitle: roleCtrl.text,
                bio: bioCtrl.text,
              );
              Get.back();
              Get.snackbar(
                'Profil Diperbarui',
                'Perubahan profil tersimpan.',
                snackPosition: SnackPosition.BOTTOM,
                margin: const EdgeInsets.all(12),
              );
            }
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
}
