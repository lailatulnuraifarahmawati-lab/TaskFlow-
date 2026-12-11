import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/notes_controller.dart';
import '../models/taskflow_models.dart';
import 'task_detail_page.dart';
import 'views/calendar_view.dart';
import 'views/dashboard_view.dart';
import 'views/groups_view.dart';
import 'views/kanban_view.dart';
import 'views/notifications_view.dart';
import 'views/profile_dialog.dart';
import 'views/task_form_dialog.dart';

/// Workspace utama TaskFlow (Mobile & Web Friendly) yang dilindungi AuthMiddleware.
class DaftarCatatanPage extends StatefulWidget {
  const DaftarCatatanPage({super.key});

  @override
  State<DaftarCatatanPage> createState() => _DaftarCatatanPageState();
}

class _DaftarCatatanPageState extends State<DaftarCatatanPage> {
  // 0: Dashboard, 1: Tugas, 2: Kanban, 3: Kalender, 4: Laporan,
  // 5: Kelompok, 6: Notifikasi, 7: Keamanan
  int _selectedIndex = 0;

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final notes = Get.find<NotesController>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Tugas & Catatan Kelompok'),
            actions: [
              // Pemilih kelompok aktif
              Obx(() {
                final active = notes.activeGroup;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: ActionChip(
                    avatar: const Icon(
                      Icons.groups_rounded,
                      size: 16,
                      color: AppTheme.espresso,
                    ),
                    label: Text(
                      active?.nama ?? 'Kelompok',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.espresso,
                      ),
                    ),
                    backgroundColor: AppTheme.oat,
                    side: BorderSide.none,
                    onPressed: () => _showQuickGroupPicker(context, notes),
                  ),
                );
              }),
              const SizedBox(width: 4),
              // Tombol Notifikasi + badge belum dibaca
              Obx(() {
                final unread = notes.unreadNotificationCount;
                return IconButton(
                  tooltip: 'Notifikasi',
                  onPressed: () => _selectTab(6),
                  icon: Badge(
                    isLabelVisible: unread > 0,
                    label: Text('$unread'),
                    child: const Icon(Icons.notifications_rounded),
                  ),
                );
              }),
              IconButton(
                tooltip: 'Detail Materi Pertemuan 11',
                onPressed: () => Get.toNamed('/materi'),
                icon: const Icon(Icons.menu_book_rounded),
              ),
              Obx(
                () => IconButton(
                  tooltip: 'Mode Gelap',
                  onPressed: auth.toggleTheme,
                  icon: Icon(
                    auth.isDarkMode.value
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                  ),
                ),
              ),
              Obx(() {
                final name = auth.userProfile.value.fullName;
                return IconButton(
                  tooltip: 'Profil Pengguna',
                  onPressed: () => showUserProfileDialog(context, auth),
                  icon: CircleAvatar(
                    radius: 14,
                    backgroundColor: AppTheme.oat,
                    child: Text(
                      name.isNotEmpty ? name[0].toUpperCase() : 'U',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.espresso,
                      ),
                    ),
                  ),
                );
              }),
              IconButton(
                tooltip: 'Logout',
                onPressed: () => _confirmLogout(auth),
                icon: const Icon(Icons.logout_rounded),
              ),
            ],
          ),
          drawer: isWide ? null : _buildMobileDrawer(context, auth, notes),
          body: Row(
            children: [
              if (isWide) _buildWebSidebar(context, auth, notes),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: _buildCurrentView(context, auth, notes),
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex <= 4 ? _selectedIndex : 0,
                  onDestinationSelected: _selectTab,
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      selectedIcon: Icon(Icons.dashboard_rounded),
                      label: 'Dashboard',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.checklist_outlined),
                      selectedIcon: Icon(Icons.checklist_rounded),
                      label: 'Tugas',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.view_kanban_outlined),
                      selectedIcon: Icon(Icons.view_kanban_rounded),
                      label: 'Kanban',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.calendar_month_outlined),
                      selectedIcon: Icon(Icons.calendar_month_rounded),
                      label: 'Kalender',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.analytics_outlined),
                      selectedIcon: Icon(Icons.analytics_rounded),
                      label: 'Laporan',
                    ),
                  ],
                ),
          floatingActionButton: Obx(() {
            final showFab =
                notes.canEditTasks && (_selectedIndex <= 2);
            if (!showFab) return const SizedBox.shrink();
            return FloatingActionButton.extended(
              onPressed: () => showTaskFormDialog(context, auth, notes),
              icon: const Icon(Icons.add_task_rounded),
              label: const Text('Tambah Tugas'),
            );
          }),
        );
      },
    );
  }

  Widget _buildCurrentView(
    BuildContext context,
    AuthController auth,
    NotesController notes,
  ) {
    switch (_selectedIndex) {
      case 0:
        return DashboardView(
          auth: auth,
          notes: notes,
          onAddTask: () => showTaskFormDialog(context, auth, notes),
          onOpenGroups: () => _selectTab(5),
          onOpenKanban: () => _selectTab(2),
          onOpenReport: () => _selectTab(4),
        );
      case 1:
        return _TasksTab(auth: auth, notes: notes);
      case 2:
        return KanbanView(notes: notes);
      case 3:
        return CalendarView(notes: notes);
      case 4:
        return _ProgressReportTab(auth: auth, notes: notes);
      case 5:
        return GroupsView(notes: notes);
      case 6:
        return NotificationsView(notes: notes);
      case 7:
      default:
        return _SecurityTab(auth: auth, notes: notes);
    }
  }

  Widget _buildWebSidebar(
    BuildContext context,
    AuthController auth,
    NotesController notes,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: 232,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          right: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: [
                _SidebarItem(
                  icon: Icons.dashboard_rounded,
                  label: 'Dashboard',
                  selected: _selectedIndex == 0,
                  onTap: () => _selectTab(0),
                ),
                _SidebarItem(
                  icon: Icons.checklist_rounded,
                  label: 'Tugas Kelompok',
                  selected: _selectedIndex == 1,
                  onTap: () => _selectTab(1),
                ),
                _SidebarItem(
                  icon: Icons.view_kanban_rounded,
                  label: 'Kanban Board',
                  selected: _selectedIndex == 2,
                  onTap: () => _selectTab(2),
                ),
                _SidebarItem(
                  icon: Icons.calendar_month_rounded,
                  label: 'Kalender & Libur',
                  selected: _selectedIndex == 3,
                  onTap: () => _selectTab(3),
                ),
                _SidebarItem(
                  icon: Icons.analytics_rounded,
                  label: 'Laporan Progres',
                  selected: _selectedIndex == 4,
                  onTap: () => _selectTab(4),
                ),
                const Divider(height: 24),
                _SidebarItem(
                  icon: Icons.groups_rounded,
                  label: 'Kelompok & Undangan',
                  selected: _selectedIndex == 5,
                  onTap: () => _selectTab(5),
                ),
                Obx(
                  () => _SidebarItem(
                    icon: Icons.notifications_rounded,
                    label: 'Notifikasi',
                    selected: _selectedIndex == 6,
                    badgeCount: notes.unreadNotificationCount,
                    onTap: () => _selectTab(6),
                  ),
                ),
                _SidebarItem(
                  icon: Icons.verified_user_rounded,
                  label: 'JWT & Keamanan',
                  selected: _selectedIndex == 7,
                  onTap: () => _selectTab(7),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Obx(() {
              final profile = auth.userProfile.value;
              return ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                tileColor: colorScheme.surfaceContainerHighest,
                onTap: () => showUserProfileDialog(context, auth),
                leading: CircleAvatar(
                  backgroundColor: colorScheme.primary,
                  child: Text(
                    profile.fullName.isNotEmpty
                        ? profile.fullName[0].toUpperCase()
                        : 'U',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(
                  profile.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                subtitle: Text(
                  profile.roleTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Drawer _buildMobileDrawer(
    BuildContext context,
    AuthController auth,
    NotesController notes,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Obx(() {
              final profile = auth.userProfile.value;
              final group = notes.activeGroup;
              return UserAccountsDrawerHeader(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.espresso, AppTheme.knitBrown],
                  ),
                ),
                accountName: Text(profile.fullName),
                accountEmail: Text(
                  '${auth.userEmail.value}\nKelompok: ${group?.nama ?? '-'} (${group?.id ?? '-'})',
                ),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: AppTheme.oat,
                  child: Text(
                    profile.fullName.isNotEmpty
                        ? profile.fullName[0].toUpperCase()
                        : 'U',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.espresso,
                    ),
                  ),
                ),
              );
            }),
            ListTile(
              leading: const Icon(Icons.groups_rounded),
              title: const Text('Manajemen Kelompok & Undangan'),
              selected: _selectedIndex == 5,
              onTap: () {
                Navigator.pop(context);
                _selectTab(5);
              },
            ),
            Obx(
              () => ListTile(
                leading: const Icon(Icons.notifications_rounded),
                title: const Text('Notifikasi'),
                trailing: notes.unreadNotificationCount > 0
                    ? CircleAvatar(
                        radius: 11,
                        backgroundColor: colorScheme.primary,
                        child: Text(
                          '${notes.unreadNotificationCount}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white,
                          ),
                        ),
                      )
                    : null,
                selected: _selectedIndex == 6,
                onTap: () {
                  Navigator.pop(context);
                  _selectTab(6);
                },
              ),
            ),
            ListTile(
              leading: const Icon(Icons.verified_user_rounded),
              title: const Text('JWT & Keamanan'),
              selected: _selectedIndex == 7,
              onTap: () {
                Navigator.pop(context);
                _selectTab(7);
              },
            ),
            ListTile(
              leading: const Icon(Icons.person_outline_rounded),
              title: const Text('Profil Pengguna'),
              onTap: () {
                Navigator.pop(context);
                showUserProfileDialog(context, auth);
              },
            ),
            ListTile(
              leading: const Icon(Icons.menu_book_rounded),
              title: const Text('Materi Pertemuan 11'),
              onTap: () {
                Navigator.pop(context);
                Get.toNamed('/materi');
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: AppTheme.danger),
              title: const Text(
                'Logout',
                style: TextStyle(color: AppTheme.danger),
              ),
              onTap: () {
                Navigator.pop(context);
                _confirmLogout(auth);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showQuickGroupPicker(BuildContext context, NotesController notes) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Pindah Kelompok',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Get.back();
                      _selectTab(5);
                    },
                    child: const Text('Kelola Kelompok'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...notes.groups.map((g) {
                final active = g.id == notes.activeGroupId.value;
                return ListTile(
                  leading: Icon(
                    active
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: active ? AppTheme.knitBrown : null,
                  ),
                  title: Text(g.nama),
                  subtitle: Text('ID: ${g.id} · Kode: ${g.inviteCode}'),
                  onTap: () {
                    notes.switchGroup(g.id);
                    Get.back();
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmLogout(AuthController auth) {
    Get.dialog(
      AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text(
          'Token sesi akan dihapus dari FlutterSecureStorage dan Anda akan dikembalikan ke Halaman Login.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Get.back();
              auth.logout();
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final int badgeCount;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        selected: selected,
        selectedTileColor: colorScheme.primaryContainer,
        leading: Icon(
          icon,
          size: 20,
          color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
        ),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        trailing: badgeCount > 0
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$badgeCount',
                  style: const TextStyle(fontSize: 11, color: Colors.white),
                ),
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}

class _TasksTab extends StatelessWidget {
  final AuthController auth;
  final NotesController notes;

  const _TasksTab({required this.auth, required this.notes});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
      children: [
        Obx(() {
          final total = notes.tasks.length;
          final done = notes.completedCount;
          final progress = total == 0 ? 0.0 : done / total;
          final group = notes.activeGroup;
          return Card(
            color: colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.verified_rounded,
                        color: colorScheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${group?.nama ?? 'Kelompok'} · ${auth.userEmail.value}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Progres Tugas Kelompok: $done dari $total selesai',
                    style: TextStyle(color: colorScheme.onPrimaryContainer),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: progress,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 12),
        TextField(
          onChanged: (val) => notes.searchQuery.value = val,
          decoration: InputDecoration(
            hintText: 'Cari judul tugas atau penanggung jawab...',
            prefixIcon: const Icon(Icons.search_rounded),
            filled: true,
            fillColor: colorScheme.surface,
            isDense: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: colorScheme.outlineVariant),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Obx(
          () => Wrap(
            spacing: 8,
            runSpacing: 6,
            children: ['Semua', 'To Do', 'In Progress', 'Done'].map((filter) {
              final selected = notes.selectedFilter.value == filter;
              return ChoiceChip(
                label: Text(filter),
                selected: selected,
                onSelected: (_) => notes.selectedFilter.value = filter,
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        Obx(() {
          final items = notes.filteredTasks;
          final canEdit = notes.canEditTasks;
          if (items.isEmpty) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text('Belum ada tugas pada filter ini.'),
              ),
            );
          }

          return Column(
            children: items.map((task) {
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  onTap: () => Get.to(() => TaskDetailPage(taskId: task.id)),
                  leading: Checkbox(
                    value: task.selesai,
                    onChanged: canEdit
                        ? (_) => notes.toggleTaskStatus(task.id)
                        : null,
                  ),
                  title: Text(
                    task.judul,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      decoration: task.selesai
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (task.deskripsi.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(task.deskripsi),
                      ],
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          _MetaTag(
                            icon: Icons.layers_outlined,
                            label: task.status.label,
                          ),
                          _MetaTag(
                            icon: Icons.person_outline,
                            label: task.penanggungJawab,
                          ),
                          _MetaTag(
                            icon: Icons.flag_outlined,
                            label: task.prioritas,
                          ),
                          _MetaTag(
                            icon: Icons.schedule_outlined,
                            label: task.tenggat,
                          ),
                          if (task.adaBukti)
                            const _MetaTag(
                              icon: Icons.photo_camera_back_rounded,
                              label: 'Ada Bukti',
                              highlightSuccess: true,
                            ),
                        ],
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (canEdit)
                        IconButton(
                          tooltip: 'Edit Tugas',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => showTaskFormDialog(
                            context,
                            auth,
                            notes,
                            existingTask: task,
                          ),
                        ),
                      IconButton(
                        tooltip: 'Detail & Bukti Foto',
                        icon: Icon(
                          task.adaBukti
                              ? Icons.photo_rounded
                              : Icons.add_a_photo_outlined,
                        ),
                        onPressed: () =>
                            Get.to(() => TaskDetailPage(taskId: task.id)),
                      ),
                      if (canEdit)
                        IconButton(
                          tooltip: 'Hapus Tugas',
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () => notes.deleteTask(task.id),
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        }),
      ],
    );
  }
}

class _MetaTag extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool highlightSuccess;

  const _MetaTag({
    required this.icon,
    required this.label,
    this.highlightSuccess = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bgColor = highlightSuccess
        ? AppTheme.success.withValues(alpha: 0.14)
        : colorScheme.surfaceContainerHighest;
    final fgColor = highlightSuccess
        ? AppTheme.success
        : colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: fgColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: highlightSuccess ? FontWeight.w600 : FontWeight.normal,
              color: fgColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tab Laporan Progres Kelompok & Per Anggota (Modul I).
class _ProgressReportTab extends StatelessWidget {
  final AuthController auth;
  final NotesController notes;

  const _ProgressReportTab({required this.auth, required this.notes});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Obx(() {
      final total = notes.tasks.length;
      final done = notes.completedCount;
      final pending = notes.pendingCount;
      final withProof = notes.proofCount;
      final percent = notes.completionPercent;
      final ratio = notes.completionRatio;
      final memberReports = notes.memberProgressReports(auth.anggotaKelompok);

      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 64,
                        height: 64,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CircularProgressIndicator(
                              value: ratio,
                              strokeWidth: 7,
                              backgroundColor:
                                  colorScheme.surfaceContainerHighest,
                            ),
                            Center(
                              child: Text(
                                '$percent%',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Progres Penyelesaian Kelompok',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$done dari $total tugas selesai ($percent%)',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: ratio,
                                minHeight: 7,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryStatBox(
                          label: 'Selesai',
                          value: '$done',
                          color: AppTheme.success,
                          icon: Icons.check_circle_outline_rounded,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SummaryStatBox(
                          label: 'Belum Selesai',
                          value: '$pending',
                          color: AppTheme.warning,
                          icon: Icons.pending_actions_rounded,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SummaryStatBox(
                          label: 'Ada Bukti',
                          value: '$withProof',
                          color: colorScheme.primary,
                          icon: Icons.photo_camera_back_rounded,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Progres Setiap Anggota',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ...memberReports.map(
            (report) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 17,
                          backgroundColor: colorScheme.primaryContainer,
                          child: Text(
                            report.nama.isNotEmpty
                                ? report.nama[0].toUpperCase()
                                : '?',
                            style: TextStyle(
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
                                report.nama,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                report.peran,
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${report.persen}%',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: report.rasio,
                        minHeight: 6,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        Text(
                          'Selesai: ${report.selesai}/${report.total}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        Text(
                          'Belum: ${report.belumSelesai}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        Text(
                          'Bukti Foto: ${report.berbukti}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    });
  }
}

class _SummaryStatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _SummaryStatBox({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _SecurityTab extends StatelessWidget {
  final AuthController auth;
  final NotesController notes;

  const _SecurityTab({required this.auth, required this.notes});

  Map<String, String>? _tryDecodeJwt(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return null;

    String decodePart(String input) {
      final normalized = base64Url.normalize(input);
      return utf8.decode(base64Url.decode(normalized));
    }

    try {
      return {
        'header': decodePart(parts[0]),
        'payload': decodePart(parts[1]),
        'signature': parts[2],
      };
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
      children: [
        Obx(() {
          final currentToken = auth.token.value;
          final decodedJwt = _tryDecodeJwt(currentToken);

          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.enhanced_encryption, color: colorScheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '05 · Secure Storage (Terenkripsi)',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text('Token tersimpan di flutter_secure_storage:'),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SelectableText(
                      currentToken.isEmpty ? '(kosong)' : currentToken,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '04 · JWT (JSON Web Token) & Header Authorization:',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SelectableText(
                      'Authorization: Bearer $currentToken',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  ),
                  if (decodedJwt != null) ...[
                    const SizedBox(height: 10),
                    _JwtPartBox(title: 'Header', content: decodedJwt['header']!),
                    const SizedBox(height: 6),
                    _JwtPartBox(title: 'Payload', content: decodedJwt['payload']!),
                    const SizedBox(height: 6),
                    _JwtPartBox(
                      title: 'Signature',
                      content: decodedJwt['signature']!,
                    ),
                  ] else ...[
                    const SizedBox(height: 8),
                    Text(
                      'Catatan: Token reqres.in berbentuk token latihan ringkas ("$currentToken"). Pada sistem JWT penuh, token terdiri dari Header.Payload.Signature.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Uji Request API dengan Bearer Token',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Membaca token dari FlutterSecureStorage lalu mengirim GET request dengan header Authorization: Bearer <token>.',
                ),
                const SizedBox(height: 12),
                Obx(
                  () => FilledButton.icon(
                    onPressed: notes.isTestingApi.value
                        ? null
                        : notes.testProtectedRequest,
                    icon: notes.isTestingApi.value
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_rounded),
                    label: const Text('Kirim Request Terproteksi'),
                  ),
                ),
                const SizedBox(height: 12),
                Obx(() {
                  final res = notes.apiTestResult.value;
                  if (res == null) return const SizedBox.shrink();
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SelectableText(
                      const JsonEncoder.withIndent('  ').convert(res),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '07 · Proteksi Route Middleware Active',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Halaman /catatan dilindungi AuthMiddleware dan NotesBinding. Jika Anda menekan Logout, token dihapus dan akses ke /catatan otomatis dialihkan ke /login.',
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: auth.logout,
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Logout & Hapus Token Secure Storage'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _JwtPartBox extends StatelessWidget {
  final String title;
  final String content;

  const _JwtPartBox({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 2),
          SelectableText(
            content,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
          ),
        ],
      ),
    );
  }
}
