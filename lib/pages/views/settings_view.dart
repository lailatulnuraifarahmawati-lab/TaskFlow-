import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_theme.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/notes_controller.dart';
import '../../widgets/flo_mascot.dart';
import '../../widgets/tudoo_ui.dart';
import 'profile_dialog.dart';

/// 13 — Settings: Profil, Notifikasi, Keamanan, dan Preferensi.
class SettingsView extends StatelessWidget {
  final AuthController auth;
  final NotesController notes;
  final VoidCallback onOpenNotifications;

  const SettingsView({
    super.key,
    required this.auth,
    required this.notes,
    required this.onOpenNotifications,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final profile = auth.userProfile.value;

      return LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final pad = AppBreakpoints.pagePadding(width);

          return ListView(
            padding: EdgeInsets.fromLTRB(pad, pad, pad, 96),
            children: [
              // 1. Profil
              TudooCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Profil Pengguna',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    Row(
                      children: [
                        TudooUserAvatar(
                          avatarId: profile.avatarId,
                          fullName: profile.fullName,
                          radius: 26,
                        ),
                        const SizedBox(width: AppSpacing.s12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profile.fullName,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                '${profile.roleTitle} · ${auth.userEmail.value}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    Wrap(
                      spacing: AppSpacing.s8,
                      runSpacing: AppSpacing.s8,
                      children: [
                        FilledButton.icon(
                          onPressed: () => showUserProfileDialog(context, auth),
                          icon: const Icon(Icons.edit_rounded),
                          label: const Text('Edit Profil'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => Get.toNamed('/profile-setup'),
                          icon: const Icon(Icons.tune_rounded),
                          label: const Text('Buka Setup Profil'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s16),

              // 2. Notifikasi
              TudooCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Notifikasi',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Pengingat Deadline & Tugas'),
                      subtitle: const Text(
                        'Terima notifikasi perubahan status dan tenggat.',
                      ),
                      value: auth.notificationsEnabled.value,
                      onChanged: auth.toggleNotificationsEnabled,
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    OutlinedButton.icon(
                      onPressed: onOpenNotifications,
                      icon: const Icon(Icons.notifications_rounded),
                      label: Text(
                        'Pusat Notifikasi (${notes.unreadNotificationCount} belum dibaca)',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s16),

              // 3. Preferensi & Aksesibilitas
              TudooCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Preferensi & Aksesibilitas',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Mode Gelap'),
                      subtitle: const Text(
                        'Gunakan palet ungu gelap untuk kenyamanan mata.',
                      ),
                      value: auth.isDarkMode.value,
                      onChanged: (_) => auth.toggleTheme(),
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Kurangi Animasi (Reduce Motion)'),
                      subtitle: const Text(
                        'Menonaktifkan animasi transisi & gerakan Flo.',
                      ),
                      value: auth.reduceMotion.value,
                      onChanged: auth.toggleReduceMotion,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s16),

              // 4. Akun
              TudooCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.account_circle_rounded,
                          color: AppTheme.primaryPurple,
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(
                          child: Text(
                            'Akun',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Text(
                      profile.email.isEmpty
                          ? 'Masuk sebagai ${profile.fullName}'
                          : 'Masuk sebagai ${profile.email}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    OutlinedButton.icon(
                      onPressed: auth.logout,
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Logout'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      );
    });
  }
}
