import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../widgets/flo_mascot.dart';
import '../widgets/tudoo_ui.dart';

/// 03 — Layar Profile Setup: nama, pilihan avatar, peran, dan preferensi dasar.
class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({super.key});

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _roleCtrl;
  late String _selectedAvatarId;
  late int _dailyGoal;
  late bool _remindersEnabled;
  late bool _reduceMotion;

  @override
  void initState() {
    super.initState();
    final auth = Get.find<AuthController>();
    final profile = auth.userProfile.value;
    _nameCtrl = TextEditingController(text: profile.fullName);
    _roleCtrl = TextEditingController(text: profile.roleTitle);
    _selectedAvatarId = profile.avatarId;
    _dailyGoal = profile.dailyGoal;
    _remindersEnabled = auth.notificationsEnabled.value;
    _reduceMotion = auth.reduceMotion.value;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _roleCtrl.dispose();
    super.dispose();
  }

  void _saveAndContinue() {
    if (!_formKey.currentState!.validate()) return;
    final auth = Get.find<AuthController>();
    auth.updateProfile(
      fullName: _nameCtrl.text,
      roleTitle: _roleCtrl.text,
      avatarId: _selectedAvatarId,
      dailyGoal: _dailyGoal,
      remindersEnabled: _remindersEnabled,
    );
    auth.toggleReduceMotion(_reduceMotion);
    Get.offAllNamed('/catatan');
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final pad = AppBreakpoints.pagePadding(width);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Setup Profil'),
        actions: [
          TextButton(
            onPressed: () => Get.offAllNamed('/catatan'),
            child: const Text('Lewati'),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(pad),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: TudooCard(
                padding: const EdgeInsets.all(AppSpacing.s24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          TudooUserAvatar(
                            avatarId: _selectedAvatarId,
                            fullName: _nameCtrl.text,
                            radius: 30,
                          ),
                          const SizedBox(width: AppSpacing.s16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Kenalan Yuk!',
                                  style:
                                      Theme.of(context).textTheme.headlineSmall,
                                ),
                                const SizedBox(height: AppSpacing.s4),
                                Text(
                                  'Pilih avatar dan atur preferensi belajarmu bersama Flo.',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      Text(
                        'Pilih Avatar',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      Wrap(
                        spacing: AppSpacing.s12,
                        runSpacing: AppSpacing.s12,
                        children: tudooAvatarOptions.map((option) {
                          final selected = option.id == _selectedAvatarId;
                          return Semantics(
                            button: true,
                            selected: selected,
                            label: 'Avatar ${option.label}',
                            child: InkWell(
                              borderRadius:
                                  BorderRadius.circular(AppRadius.button),
                              onTap: () =>
                                  setState(() => _selectedAvatarId = option.id),
                              child: Container(
                                width: 88,
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.s12,
                                  horizontal: AppSpacing.s8,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppTheme.softLavender
                                      : Theme.of(context).colorScheme.surface,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.button),
                                  border: Border.all(
                                    color: selected
                                        ? AppTheme.primaryPurple
                                        : Theme.of(context)
                                            .colorScheme
                                            .outlineVariant,
                                    width: selected ? 2 : 1,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      option.icon,
                                      color: option.color,
                                      size: 28,
                                    ),
                                    const SizedBox(height: AppSpacing.s4),
                                    Text(
                                      option.label,
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nama Tampilan',
                          prefixIcon: Icon(Icons.person_rounded),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Nama wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      TextFormField(
                        controller: _roleCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Peran di Tim',
                          prefixIcon: Icon(Icons.work_outline_rounded),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s20),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Target Tugas Harian: $_dailyGoal tugas',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                          const TudooBadge(
                            label: 'XP Boost',
                            icon: Icons.bolt_rounded,
                          ),
                        ],
                      ),
                      Slider(
                        value: _dailyGoal.toDouble(),
                        min: 1,
                        max: 8,
                        divisions: 7,
                        label: '$_dailyGoal tugas/hari',
                        onChanged: (v) =>
                            setState(() => _dailyGoal = v.round()),
                      ),
                      const Divider(height: AppSpacing.s24),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Pengingat Deadline Harian'),
                        subtitle: const Text(
                          'Tampilkan notifikasi saat tugas mendekati tenggat.',
                        ),
                        value: _remindersEnabled,
                        onChanged: (val) =>
                            setState(() => _remindersEnabled = val),
                      ),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Kurangi Animasi (Reduce Motion)'),
                        subtitle: const Text(
                          'Nonaktifkan animasi mengambang dan transisi berlebih.',
                        ),
                        value: _reduceMotion,
                        onChanged: (val) => setState(() => _reduceMotion = val),
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      ElevatedButton.icon(
                        onPressed: _saveAndContinue,
                        icon: const Icon(Icons.check_circle_rounded),
                        label: const Text('Simpan & Masuk ke TUDOO'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
