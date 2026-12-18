import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_theme.dart';
import '../../controllers/notes_controller.dart';
import '../../widgets/tudoo_ui.dart';

/// 09 — Group Dashboard: Progress, Anggota, Aktivitas, dan Shortcut Board.
class GroupDashboardView extends StatelessWidget {
  final NotesController notes;
  final VoidCallback onOpenKanban;
  final VoidCallback onOpenMembers;
  final VoidCallback onOpenTasks;
  final VoidCallback onAddTask;

  const GroupDashboardView({
    super.key,
    required this.notes,
    required this.onOpenKanban,
    required this.onOpenMembers,
    required this.onOpenTasks,
    required this.onAddTask,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final group = notes.activeGroup;
      if (group == null) {
        return const Center(child: Text('Belum ada grup aktif.'));
      }

      final total = notes.tasks.length;
      final todo = notes.todoCount;
      final inProg = notes.inProgressCount;
      final review = notes.reviewCount;
      final done = notes.completedCount;
      final ratio = notes.completionRatio;
      final percent = notes.completionPercent;
      final activities = notes.notifications.take(5).toList();

      return LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final pad = AppBreakpoints.pagePadding(width);
          final isTwoCol = width >= 768;

          final progressCard = TudooCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Progress Grup',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.s16),
                Row(
                  children: [
                    SizedBox(
                      width: 76,
                      height: 76,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            value: ratio,
                            strokeWidth: 8,
                            backgroundColor: AppTheme.softLavender,
                            valueColor: const AlwaysStoppedAnimation(
                              AppTheme.primaryPurple,
                            ),
                          ),
                          Center(
                            child: Text(
                              '$percent%',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$done dari $total tugas selesai',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Text(
                            '${notes.proofCount} tugas memiliki lampiran bukti.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s16),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  children: [
                    TudooBadge.xp('To Do: $todo'),
                    TudooBadge.info('In Progress: $inProg'),
                    TudooBadge(label: 'Review: $review'),
                    TudooBadge.success('Done: $done'),
                  ],
                ),
              ],
            ),
          );

          final shortcutsCard = TudooCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Shortcut Board & Aksi',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.s12),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  children: [
                    FilledButton.icon(
                      onPressed: onOpenKanban,
                      icon: const Icon(Icons.view_kanban_rounded),
                      label: const Text('Buka Kanban Board'),
                    ),
                    OutlinedButton.icon(
                      onPressed: onOpenTasks,
                      icon: const Icon(Icons.checklist_rounded),
                      label: const Text('Daftar Tugas'),
                    ),
                    if (notes.canEditTasks)
                      OutlinedButton.icon(
                        onPressed: onAddTask,
                        icon: const Icon(Icons.add_task_rounded),
                        label: const Text('Tambah Tugas'),
                      ),
                    OutlinedButton.icon(
                      onPressed: onOpenMembers,
                      icon: const Icon(Icons.people_alt_rounded),
                      label: const Text('Kelola Members'),
                    ),
                  ],
                ),
              ],
            ),
          );

          final membersCard = TudooCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Anggota Grup (${group.members.length})',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    TextButton(
                      onPressed: onOpenMembers,
                      child: const Text('Detail'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s8),
                ...group.members.take(4).map((m) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.softLavender,
                      child: Text(
                        m.nama.isNotEmpty ? m.nama[0].toUpperCase() : '?',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.darkPurple,
                        ),
                      ),
                    ),
                    title: Text(m.nama),
                    subtitle: Text(m.peran),
                    trailing: TudooBadge(label: m.akses.label),
                  );
                }),
              ],
            ),
          );

          final activityCard = TudooCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Aktivitas Terbaru',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.s12),
                if (activities.isEmpty)
                  Text(
                    'Belum ada aktivitas di grup ini.',
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                else
                  ...activities.map((a) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.bolt_rounded,
                            size: 18,
                            color: AppTheme.primaryPurple,
                          ),
                          const SizedBox(width: AppSpacing.s8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  a.title,
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                Text(
                                  a.message,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          );

          return ListView(
            padding: EdgeInsets.fromLTRB(pad, pad, pad, 96),
            children: [
              TudooCard(
                color: AppTheme.softLavender,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.s8,
                      runSpacing: AppSpacing.s8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          group.nama,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(color: AppTheme.darkPurple),
                        ),
                        TudooBadge(
                          label: group.id,
                          backgroundColor: AppTheme.white,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(group.deskripsi),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              if (isTwoCol) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: progressCard),
                    const SizedBox(width: AppSpacing.s16),
                    Expanded(child: shortcutsCard),
                  ],
                ),
                const SizedBox(height: AppSpacing.s16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: membersCard),
                    const SizedBox(width: AppSpacing.s16),
                    Expanded(child: activityCard),
                  ],
                ),
              ] else ...[
                progressCard,
                const SizedBox(height: AppSpacing.s12),
                shortcutsCard,
                const SizedBox(height: AppSpacing.s12),
                membersCard,
                const SizedBox(height: AppSpacing.s12),
                activityCard,
              ],
            ],
          );
        },
      );
    });
  }
}
