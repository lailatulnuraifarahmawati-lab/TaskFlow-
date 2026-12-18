import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/notes_controller.dart';
<<<<<<< HEAD
import 'task_detail_page.dart';
=======
import '../controllers/rewards_controller.dart';
import '../widgets/flo_mascot.dart';
import '../widgets/theme_toggle_button.dart';
import '../widgets/tudoo_ui.dart';
>>>>>>> 29b4f5c (tambah fitur ganti tema dan welcome screen)
import 'views/calendar_view.dart';
import 'views/dashboard_view.dart';
import 'views/group_dashboard_view.dart';
import 'views/groups_view.dart';
import 'views/kanban_view.dart';
import 'views/members_view.dart';
import 'views/notifications_view.dart';
import 'views/rewards_view.dart';
import 'views/settings_view.dart';
import 'views/task_form_dialog.dart';
import 'views/tasks_view.dart';

/// Shell utama TUDOO dengan 4 breakpoint responsif:
/// - 320–374 px: compact mobile (1 kolom, konten ringkas)
/// - 375–767 px: mobile (1 kolom, navigasi bawah)
/// - 768–1023 px: tablet (NavigationRail + 2 kolom)
/// - 1024+ px: desktop (Sidebar + konten utama + navigasi keyboard)
class DaftarCatatanPage extends StatefulWidget {
  const DaftarCatatanPage({super.key});

  @override
  State<DaftarCatatanPage> createState() => _DaftarCatatanPageState();
}

class _DaftarCatatanPageState extends State<DaftarCatatanPage> {
  // 0: Dashboard, 1: My Tasks, 2: Kanban, 3: Calendar, 4: Groups,
  // 5: Group Dashboard, 6: Members, 7: Rewards, 8: Settings, 9: Notifications
  int _selectedIndex = 0;

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final notes = Get.find<NotesController>();
    final rewards = Get.find<RewardsController>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isDesktop = AppBreakpoints.isDesktop(width);
        final isTablet = AppBreakpoints.isTablet(width);
        final isMobile = AppBreakpoints.isMobile(width);
        final isCompact = AppBreakpoints.isCompactMobile(width);

        return FocusTraversalGroup(
          policy: OrderedTraversalPolicy(),
          child: Scaffold(
            appBar: AppBar(
              title: TudooLogo(size: isCompact ? 28 : 30, showLabel: !isCompact),
              actions: [
                if (!isCompact)
                  Obx(() {
                    final active = notes.activeGroup;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: ActionChip(
                        avatar: const Icon(
                          Icons.groups_rounded,
                          size: 16,
                          color: AppTheme.darkPurple,
                        ),
                        label: Text(
                          active?.nama ?? 'Grup',
                          overflow: TextOverflow.ellipsis,
                        ),
                        onPressed: () => _showQuickGroupPicker(context, notes),
                      ),
                    );
                  }),
                if (!isCompact) const SizedBox(width: AppSpacing.s4),
                Obx(
                  () => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => _selectTab(7),
                      child: TudooBadge.xp('${rewards.xp.value} XP'),
                    ),
                  ),
                ),
                Obx(() {
                  final unread = notes.unreadNotificationCount;
                  return IconButton(
                    tooltip: 'Notifikasi',
                    onPressed: () => _selectTab(9),
                    icon: Badge(
                      isLabelVisible: unread > 0,
                      label: Text('$unread'),
                      child: const Icon(Icons.notifications_rounded),
                    ),
                  );
                }),
                if (!isCompact)
                  IconButton(
                    tooltip: 'Pengaturan',
                    onPressed: () => _selectTab(8),
                    icon: const Icon(Icons.settings_rounded),
                  ),
                const ThemeToggleButton(),
                // Logout selalu terlihat: tombol berlabel di layar lebar,
                // ikon saja di HP.
                if (isMobile)
                  IconButton(
                    tooltip: 'Logout',
                    onPressed: auth.logout,
                    icon: const Icon(Icons.logout_rounded),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: TextButton.icon(
                      onPressed: auth.logout,
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: const Text('Logout'),
                    ),
                  ),
                const SizedBox(width: AppSpacing.s8),
              ],
            ),
            drawer: isMobile
                ? _buildMobileDrawer(context, auth, notes, rewards)
                : null,
            body: Row(
              children: [
                if (isDesktop) _buildDesktopSidebar(context, auth, notes, rewards),
                if (isTablet) _buildTabletRail(context, notes),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: _buildCurrentView(context, auth, notes, rewards),
                    ),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: isMobile
                ? NavigationBar(
                    selectedIndex: _selectedIndex <= 4 ? _selectedIndex : 0,
                    onDestinationSelected: _selectTab,
                    labelBehavior: isCompact
                        ? NavigationDestinationLabelBehavior.onlyShowSelected
                        : NavigationDestinationLabelBehavior.alwaysShow,
                    destinations: const [
                      NavigationDestination(
                        icon: Icon(Icons.dashboard_rounded),
                        label: 'Dashboard',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.checklist_rounded),
                        label: 'My Tasks',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.view_kanban_rounded),
                        label: 'Kanban',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.calendar_month_rounded),
                        label: 'Calendar',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.groups_rounded),
                        label: 'Groups',
                      ),
                    ],
                  )
                : null,
            floatingActionButton: Obx(() {
              final showFab =
                  notes.canEditTasks && (_selectedIndex <= 2 || _selectedIndex == 5);
              if (!showFab) return const SizedBox.shrink();
              return FloatingActionButton.extended(
                onPressed: () => showTaskFormDialog(context, auth, notes),
                icon: const Icon(Icons.add_task_rounded),
                label: const Text('Tugas Baru'),
              );
            }),
          ),
        );
      },
    );
  }

  Widget _buildCurrentView(
    BuildContext context,
    AuthController auth,
    NotesController notes,
    RewardsController rewards,
  ) {
    switch (_selectedIndex) {
      case 0:
        return DashboardView(
          auth: auth,
          notes: notes,
          rewards: rewards,
          onAddTask: () => showTaskFormDialog(context, auth, notes),
          onOpenTasks: () => _selectTab(1),
          onOpenKanban: () => _selectTab(2),
          onOpenRewards: () => _selectTab(7),
          onOpenGroupDashboard: () => _selectTab(5),
        );
      case 1:
        return TasksView(auth: auth, notes: notes);
      case 2:
        return KanbanView(notes: notes);
      case 3:
        return CalendarView(notes: notes);
      case 4:
        return GroupsView(
          notes: notes,
          onOpenGroupDashboard: () => _selectTab(5),
          onOpenMembers: () => _selectTab(6),
        );
      case 5:
        return GroupDashboardView(
          notes: notes,
          onOpenKanban: () => _selectTab(2),
          onOpenMembers: () => _selectTab(6),
          onOpenTasks: () => _selectTab(1),
          onAddTask: () => showTaskFormDialog(context, auth, notes),
        );
      case 6:
        return MembersView(notes: notes);
      case 7:
        return RewardsView(auth: auth, rewards: rewards);
      case 8:
        return SettingsView(
          auth: auth,
          notes: notes,
          onOpenNotifications: () => _selectTab(9),
        );
      case 9:
      default:
        return NotificationsView(notes: notes);
    }
  }

  Widget _buildTabletRail(BuildContext context, NotesController notes) {
    return NavigationRail(
      selectedIndex: _selectedIndex <= 8 ? _selectedIndex : 0,
      onDestinationSelected: _selectTab,
      labelType: NavigationRailLabelType.selected,
      destinations: const [
        NavigationRailDestination(
          icon: Icon(Icons.dashboard_rounded),
          label: Text('Dashboard'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.checklist_rounded),
          label: Text('My Tasks'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.view_kanban_rounded),
          label: Text('Kanban'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.calendar_month_rounded),
          label: Text('Calendar'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.groups_rounded),
          label: Text('Groups'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.analytics_rounded),
          label: Text('Grup Info'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.people_alt_rounded),
          label: Text('Members'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.workspace_premium_rounded),
          label: Text('Rewards'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.settings_rounded),
          label: Text('Settings'),
        ),
      ],
    );
  }

  Widget _buildDesktopSidebar(
    BuildContext context,
    AuthController auth,
    NotesController notes,
    RewardsController rewards,
  ) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 248,
      decoration: BoxDecoration(
        border: Border(right: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Material(
        color: scheme.surface,
        child: Column(
        children: [
          const SizedBox(height: AppSpacing.s12),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
              children: [
                _SidebarItem(
                  icon: Icons.dashboard_rounded,
                  label: 'Dashboard',
                  selected: _selectedIndex == 0,
                  onTap: () => _selectTab(0),
                ),
                _SidebarItem(
                  icon: Icons.checklist_rounded,
                  label: 'My Tasks',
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
                  label: 'Calendar',
                  selected: _selectedIndex == 3,
                  onTap: () => _selectTab(3),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.s8),
                  child: Divider(),
                ),
                _SidebarItem(
                  icon: Icons.groups_rounded,
                  label: 'Groups',
                  selected: _selectedIndex == 4,
                  onTap: () => _selectTab(4),
                ),
                _SidebarItem(
                  icon: Icons.analytics_rounded,
                  label: 'Group Dashboard',
                  selected: _selectedIndex == 5,
                  onTap: () => _selectTab(5),
                ),
                _SidebarItem(
                  icon: Icons.people_alt_rounded,
                  label: 'Members',
                  selected: _selectedIndex == 6,
                  onTap: () => _selectTab(6),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.s8),
                  child: Divider(),
                ),
                Obx(
                  () => _SidebarItem(
                    icon: Icons.workspace_premium_rounded,
                    label: 'Rewards · Lv ${rewards.level}',
                    selected: _selectedIndex == 7,
                    onTap: () => _selectTab(7),
                  ),
                ),
                Obx(
                  () => _SidebarItem(
                    icon: Icons.notifications_rounded,
                    label: 'Notifikasi',
                    selected: _selectedIndex == 9,
                    badgeCount: notes.unreadNotificationCount,
                    onTap: () => _selectTab(9),
                  ),
                ),
                _SidebarItem(
                  icon: Icons.settings_rounded,
                  label: 'Settings',
                  selected: _selectedIndex == 8,
                  onTap: () => _selectTab(8),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s12),
            child: Obx(() {
              final profile = auth.userProfile.value;
              return ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.input),
                ),
                tileColor: scheme.surfaceContainerHighest,
                onTap: () => _selectTab(8),
                leading: TudooUserAvatar(
                  avatarId: profile.avatarId,
                  fullName: profile.fullName,
                  radius: 18,
                ),
                title: Text(
                  profile.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                subtitle: Text(
                  profile.roleTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              );
            }),
          ),
        ],
      ),
      ),
    );
  }

  Drawer _buildMobileDrawer(
    BuildContext context,
    AuthController auth,
    NotesController notes,
    RewardsController rewards,
  ) {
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
                    colors: [AppTheme.primaryPurple, AppTheme.darkPurple],
                  ),
                ),
                accountName: Text(profile.fullName),
                accountEmail: Text(
                  '${auth.userEmail.value}\nGrup: ${group?.nama ?? '-'}',
                ),
                currentAccountPicture: TudooUserAvatar(
                  avatarId: profile.avatarId,
                  fullName: profile.fullName,
                  radius: 26,
                ),
              );
            }),
            ListTile(
              leading: const Icon(Icons.analytics_rounded),
              title: const Text('Group Dashboard'),
              selected: _selectedIndex == 5,
              onTap: () {
                Navigator.pop(context);
                _selectTab(5);
              },
            ),
            ListTile(
              leading: const Icon(Icons.people_alt_rounded),
              title: const Text('Members'),
              selected: _selectedIndex == 6,
              onTap: () {
                Navigator.pop(context);
                _selectTab(6);
              },
            ),
            Obx(
              () => ListTile(
                leading: const Icon(Icons.workspace_premium_rounded),
                title: Text('Rewards (Level ${rewards.level})'),
                selected: _selectedIndex == 7,
                onTap: () {
                  Navigator.pop(context);
                  _selectTab(7);
                },
              ),
            ),
            Obx(
              () => ListTile(
                leading: const Icon(Icons.notifications_rounded),
                title: const Text('Notifikasi'),
                trailing: notes.unreadNotificationCount > 0
                    ? TudooBadge(label: '${notes.unreadNotificationCount}')
                    : null,
                selected: _selectedIndex == 9,
                onTap: () {
                  Navigator.pop(context);
                  _selectTab(9);
                },
              ),
            ),
            ListTile(
              leading: const Icon(Icons.settings_rounded),
              title: const Text('Settings'),
              selected: _selectedIndex == 8,
              onTap: () {
                Navigator.pop(context);
                _selectTab(8);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: AppTheme.dangerInk),
              title: const Text(
                'Logout',
                style: TextStyle(color: AppTheme.dangerInk),
              ),
              onTap: () {
                Navigator.pop(context);
                auth.logout();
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
        padding: const EdgeInsets.all(AppSpacing.s20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.modal),
          ),
        ),
        child: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Pindah Grup',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Get.back();
                      _selectTab(4);
                    },
                    child: const Text('Kelola Grup'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s8),
              ...notes.groups.map((g) {
                final active = g.id == notes.activeGroupId.value;
                return ListTile(
                  leading: Icon(
                    active
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: active ? AppTheme.primaryPurple : null,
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
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s4),
      child: ListTile(
        dense: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
        ),
        selected: selected,
        selectedTileColor: AppTheme.softLavender,
        leading: Icon(
          icon,
          size: 20,
          color: selected ? AppTheme.primaryPurple : AppTheme.mutedText,
        ),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? AppTheme.darkPurple : null,
          ),
        ),
        trailing: badgeCount > 0 ? TudooBadge(label: '$badgeCount') : null,
        onTap: onTap,
      ),
    );
  }
}
