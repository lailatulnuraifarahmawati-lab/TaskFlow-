import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_theme.dart';
import '../../controllers/auth_controller.dart';
import '../../widgets/flo_mascot.dart';

/// Dialog Pengelolaan Profil Pengguna (Nama, Avatar, Peran, Bio).
void showUserProfileDialog(BuildContext context, AuthController auth) {
  final profile = auth.userProfile.value;
  final nameCtrl = TextEditingController(text: profile.fullName);
  final roleCtrl = TextEditingController(text: profile.roleTitle);
  final bioCtrl = TextEditingController(text: profile.bio);
  var selectedAvatarId = profile.avatarId;
  final formKey = GlobalKey<FormState>();

  Get.dialog(
    StatefulBuilder(
      builder: (context, setState) {
        return AlertDialog(
          title: const Text('Edit Profil'),
          content: SizedBox(
            width: double.maxFinite,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TudooUserAvatar(
                      avatarId: selectedAvatarId,
                      fullName: nameCtrl.text,
                      radius: 30,
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Text(
                      auth.userEmail.value.isEmpty
                          ? 'Belum login'
                          : auth.userEmail.value,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    Wrap(
                      spacing: AppSpacing.s8,
                      runSpacing: AppSpacing.s8,
                      children: tudooAvatarOptions.map((opt) {
                        final selected = opt.id == selectedAvatarId;
                        return ChoiceChip(
                          avatar: Icon(opt.icon, size: 16, color: opt.color),
                          label: Text(opt.label),
                          selected: selected,
                          onSelected: (_) =>
                              setState(() => selectedAvatarId = opt.id),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama Lengkap',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Nama wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    TextFormField(
                      controller: roleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Peran / Jabatan',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    TextFormField(
                      controller: bioCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Bio Singkat',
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
                    avatarId: selectedAvatarId,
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
        );
      },
    ),
  );
}
