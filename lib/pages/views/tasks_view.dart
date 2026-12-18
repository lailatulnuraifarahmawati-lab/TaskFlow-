import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_theme.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/notes_controller.dart';
import '../../models/tudoo_models.dart';
import '../../widgets/tudoo_ui.dart';
import '../task_detail_page.dart';
import 'task_form_dialog.dart';

/// 05 — My Tasks: Search, Filter (Status & Prioritas), Sort, dan Daftar Tugas.
class TasksView extends StatelessWidget {
  final AuthController auth;
  final NotesController notes;

  const TasksView({
    super.key,
    required this.auth,
    required this.notes,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final pad = AppBreakpoints.pagePadding(width);

    return ListView(
      padding: EdgeInsets.fromLTRB(pad, pad, pad, 96),
      children: [
        Obx(() {
          final total = notes.tasks.length;
          final done = notes.completedCount;
          final progress = total == 0 ? 0.0 : done / total;
          final group = notes.activeGroup;
          return TudooCard(
            color: AppTheme.softLavender,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.checklist_rounded,
                      color: AppTheme.darkPurple,
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    Expanded(
                      child: Text(
                        group?.nama ?? 'Daftar Tugas',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(color: AppTheme.darkPurple),
                      ),
                    ),
                    TudooBadge(label: '$done / $total selesai'),
                  ],
                ),
                const SizedBox(height: AppSpacing.s12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: AppTheme.white,
                    valueColor:
                        const AlwaysStoppedAnimation(AppTheme.primaryPurple),
                  ),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: AppSpacing.s12),

        // Search & Sort row
        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 520;
            final searchField = TextField(
              onChanged: (val) => notes.searchQuery.value = val,
              decoration: const InputDecoration(
                hintText: 'Cari judul tugas atau penanggung jawab...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            );
            final sortDropdown = Obx(
              () => DropdownButtonFormField<String>(
                initialValue: notes.sortBy.value,
                decoration: const InputDecoration(
                  labelText: 'Urutkan',
                  prefixIcon: Icon(Icons.sort_rounded),
                ),
                items: const [
                  DropdownMenuItem(value: 'newest', child: Text('Terbaru')),
                  DropdownMenuItem(
                    value: 'deadline',
                    child: Text('Deadline Terdekat'),
                  ),
                  DropdownMenuItem(
                    value: 'priority',
                    child: Text('Prioritas Tertinggi'),
                  ),
                  DropdownMenuItem(value: 'title', child: Text('Judul A–Z')),
                ],
                onChanged: (val) {
                  if (val != null) notes.sortBy.value = val;
                },
              ),
            );

            if (isNarrow) {
              return Column(
                children: [
                  searchField,
                  const SizedBox(height: AppSpacing.s8),
                  sortDropdown,
                ],
              );
            }
            return Row(
              children: [
                Expanded(flex: 3, child: searchField),
                const SizedBox(width: AppSpacing.s12),
                Expanded(flex: 2, child: sortDropdown),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.s12),

        // Status filter chips
        Obx(
          () => Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: ['Semua', 'To Do', 'In Progress', 'Review', 'Done']
                .map((filter) {
              final selected = notes.selectedFilter.value == filter;
              return ChoiceChip(
                label: Text(filter),
                selected: selected,
                onSelected: (_) => notes.selectedFilter.value = filter,
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: AppSpacing.s8),

        // Priority filter chips
        Obx(
          () => Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Prioritas:',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              ...['Semua', 'Tinggi', 'Sedang', 'Rendah'].map((p) {
                final selected = notes.selectedPriority.value == p;
                return FilterChip(
                  label: Text(p),
                  selected: selected,
                  onSelected: (_) => notes.selectedPriority.value = p,
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s16),

        // Task list
        Obx(() {
          final items = notes.filteredTasks;
          final canEdit = notes.canEditTasks;
          if (items.isEmpty) {
            return TudooCard(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s24),
                child: Column(
                  children: [
                    const Icon(
                      Icons.inbox_rounded,
                      size: 40,
                      color: AppTheme.lavender,
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Text(
                      'Tidak ada tugas pada filter ini.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: items.map((task) {
              final isHigh = task.prioritas == 'Tinggi';
              final checklistTotal = task.checklist.length;
              final checklistDone = task.checklistDoneCount;

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                child: TudooCard(
                  onTap: () => Get.to(() => TaskDetailPage(taskId: task.id)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        label: 'Tandai selesai ${task.judul}',
                        child: Checkbox(
                          value: task.selesai,
                          onChanged: canEdit
                              ? (_) => notes.toggleTaskStatus(task.id)
                              : null,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              task.judul,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    decoration: task.selesai
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                  ),
                            ),
                            if (task.deskripsi.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.s4),
                              Text(
                                task.deskripsi,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                            const SizedBox(height: AppSpacing.s8),
                            Wrap(
                              spacing: AppSpacing.s8,
                              runSpacing: AppSpacing.s4,
                              children: [
                                _statusBadge(task.status),
                                isHigh
                                    ? TudooBadge.danger(
                                        task.prioritas,
                                        icon: Icons.flag_rounded,
                                      )
                                    : TudooBadge(
                                        label: task.prioritas,
                                        icon: Icons.flag_rounded,
                                      ),
                                TudooBadge.info(
                                  task.tenggat,
                                  icon: Icons.schedule_rounded,
                                ),
                                TudooBadge(
                                  label: task.penanggungJawab,
                                  icon: Icons.person_rounded,
                                ),
                                if (checklistTotal > 0)
                                  TudooBadge(
                                    label: '$checklistDone/$checklistTotal',
                                    icon: Icons.fact_check_rounded,
                                  ),
                                if (task.adaBukti)
                                  TudooBadge.success(
                                    'Lampiran',
                                    icon: Icons.attachment_rounded,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (canEdit)
                        PopupMenuButton<String>(
                          tooltip: 'Opsi Tugas',
                          icon: const Icon(Icons.more_vert_rounded),
                          onSelected: (value) {
                            if (value == 'edit') {
                              showTaskFormDialog(
                                context,
                                auth,
                                notes,
                                existingTask: task,
                              );
                            } else if (value == 'detail') {
                              Get.to(() => TaskDetailPage(taskId: task.id));
                            } else if (value == 'delete') {
                              notes.deleteTask(task.id);
                            }
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                              value: 'detail',
                              child: Text('Detail & Checklist'),
                            ),
                            PopupMenuItem(
                              value: 'edit',
                              child: Text('Edit Tugas'),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Hapus Tugas'),
                            ),
                          ],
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

  Widget _statusBadge(TaskStatus status) {
    switch (status) {
      case TaskStatus.done:
        return TudooBadge.success(status.label, icon: Icons.check_circle_rounded);
      case TaskStatus.review:
        return TudooBadge(
          label: status.label,
          icon: Icons.rate_review_rounded,
          backgroundColor: AppTheme.softLavender,
          foregroundColor: AppTheme.darkPurple,
        );
      case TaskStatus.inProgress:
        return TudooBadge.info(status.label, icon: Icons.autorenew_rounded);
      case TaskStatus.todo:
        return TudooBadge.xp(status.label);
    }
  }
}
