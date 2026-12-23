import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_theme.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/notes_controller.dart';
import '../../models/taskflow_models.dart';
import '../task_detail_page.dart';

/// Dashboard responsif (mobile & web friendly) menampilkan ringkasan tugas,
/// progres kelompok, dan deadline terdekat (Modul C).
class DashboardView extends StatelessWidget {
  final AuthController auth;
  final NotesController notes;
  final VoidCallback onAddTask;
  final VoidCallback onOpenGroups;
  final VoidCallback onOpenKanban;
  final VoidCallback onOpenReport;

  const DashboardView({
    super.key,
    required this.auth,
    required this.notes,
    required this.onAddTask,
    required this.onOpenGroups,
    required this.onOpenKanban,
    required this.onOpenReport,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Obx(() {
      final group = notes.activeGroup;
      final profile = auth.userProfile.value;
      final total = notes.tasks.length;
      final todo = notes.todoCount;
      final inProg = notes.inProgressCount;
      final done = notes.completedCount;
      final percent = notes.completionPercent;
      final ratio = notes.completionRatio;
      final deadlines = notes.upcomingDeadlines.take(4).toList();

      return LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 760;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              // Banner sambutan & info kelompok aktif
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppTheme.espresso,
                      AppTheme.cocoa,
                      AppTheme.knitBrown,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.espresso.withValues(alpha: 0.20),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.groups_rounded,
                                size: 14,
                                color: AppTheme.oat,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${group?.nama ?? 'Kelompok'} · ${group?.id ?? ''}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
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
                            color: AppTheme.oat.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Akses: ${notes.currentUserAccess.label}',
                            style: const TextStyle(
                              color: AppTheme.cream,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Halo, ${profile.fullName}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      group?.deskripsi ??
                          'Pantau progres tugas kelompok, deadline, dan kolaborasi tim.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        if (notes.canEditTasks)
                          ElevatedButton.icon(
                            onPressed: onAddTask,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.paper,
                              foregroundColor: AppTheme.espresso,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.add_task_rounded, size: 18),
                            label: const Text('Tugas Baru'),
                          ),
                        OutlinedButton.icon(
                          onPressed: onOpenGroups,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(
                              color: AppTheme.oat.withValues(alpha: 0.7),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.share_rounded, size: 18),
                          label: const Text('Kelompok & Undangan'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Grid KPI 4 metrik (4 kolom di web, 2x2 di mobile)
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: isWide ? 4 : 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: isWide ? 1.55 : 1.45,
                children: [
                  _KpiCard(
                    title: 'Seluruh Tugas',
                    value: '$total',
                    icon: Icons.assignment_rounded,
                    accent: colorScheme.primary,
                  ),
                  _KpiCard(
                    title: 'Belum Dikerjakan',
                    value: '$todo',
                    icon: Icons.radio_button_unchecked_rounded,
                    accent: AppTheme.warning,
                  ),
                  _KpiCard(
                    title: 'Sedang Dikerjakan',
                    value: '$inProg',
                    icon: Icons.autorenew_rounded,
                    accent: AppTheme.caramel,
                  ),
                  _KpiCard(
                    title: 'Tugas Selesai',
                    value: '$done',
                    icon: Icons.check_circle_rounded,
                    accent: AppTheme.success,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Ringkasan Progres & Deadline Terdekat
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 5,
                      child: _ProgressSummaryCard(
                        percent: percent,
                        ratio: ratio,
                        done: done,
                        total: total,
                        proofCount: notes.proofCount,
                        onOpenKanban: onOpenKanban,
                        onOpenReport: onOpenReport,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 6,
                      child: _DeadlinesCard(deadlines: deadlines),
                    ),
                  ],
                )
              else ...[
                _ProgressSummaryCard(
                  percent: percent,
                  ratio: ratio,
                  done: done,
                  total: total,
                  proofCount: notes.proofCount,
                  onOpenKanban: onOpenKanban,
                  onOpenReport: onOpenReport,
                ),
                const SizedBox(height: 14),
                _DeadlinesCard(deadlines: deadlines),
              ],
            ],
          );
        },
      );
    });
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color accent;

  const _KpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: accent),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ],
            ),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressSummaryCard extends StatelessWidget {
  final int percent;
  final double ratio;
  final int done;
  final int total;
  final int proofCount;
  final VoidCallback onOpenKanban;
  final VoidCallback onOpenReport;

  const _ProgressSummaryCard({
    required this.percent,
    required this.ratio,
    required this.done,
    required this.total,
    required this.proofCount,
    required this.onOpenKanban,
    required this.onOpenReport,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ringkasan Progres Kelompok',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                SizedBox(
                  width: 68,
                  height: 68,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: ratio,
                        strokeWidth: 7,
                        backgroundColor: colorScheme.surfaceContainerHighest,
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
                        '$done dari $total tugas telah selesai',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$proofCount tugas sudah dilampiri bukti foto',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 10),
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
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: onOpenKanban,
                  icon: const Icon(Icons.view_kanban_rounded, size: 16),
                  label: const Text('Buka Kanban'),
                ),
                TextButton.icon(
                  onPressed: onOpenReport,
                  icon: const Icon(Icons.analytics_outlined, size: 16),
                  label: const Text('Laporan Lengkap'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DeadlinesCard extends StatelessWidget {
  final List<GroupTaskItem> deadlines;

  const _DeadlinesCard({required this.deadlines});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.event_available_rounded, color: colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Deadline Terdekat',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (deadlines.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('Semua tugas kelompok sudah selesai!'),
              )
            else
              Column(
                children: deadlines.map((task) {
                  final statusColor = task.status == TaskStatus.inProgress
                      ? AppTheme.caramel
                      : AppTheme.warning;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    onTap: () => Get.to(() => TaskDetailPage(taskId: task.id)),
                    leading: CircleAvatar(
                      radius: 16,
                      backgroundColor: statusColor.withValues(alpha: 0.14),
                      child: Icon(
                        Icons.schedule_rounded,
                        size: 16,
                        color: statusColor,
                      ),
                    ),
                    title: Text(
                      task.judul,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${task.penanggungJawab} · ${task.status.label}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        task.tenggat,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}
