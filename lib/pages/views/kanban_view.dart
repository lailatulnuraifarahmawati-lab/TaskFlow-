import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_theme.dart';
import '../../controllers/notes_controller.dart';
import '../../models/tudoo_models.dart';
import '../../widgets/tudoo_ui.dart';
import '../task_detail_page.dart';

/// 10 — Kanban Board: 4 Kolom (To Do, In Progress, Review, Done) responsif.
class KanbanView extends StatefulWidget {
  final NotesController notes;

  const KanbanView({super.key, required this.notes});

  @override
  State<KanbanView> createState() => _KanbanViewState();
}

class _KanbanViewState extends State<KanbanView> {
  TaskStatus _mobileStatus = TaskStatus.todo;

  Color _accentFor(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return AppTheme.xpGold;
      case TaskStatus.inProgress:
        return AppTheme.info;
      case TaskStatus.review:
        return AppTheme.lavender;
      case TaskStatus.done:
        return AppTheme.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final canEdit = widget.notes.canEditTasks;

      return LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final pad = AppBreakpoints.pagePadding(width);

          // Desktop (>= 1024 px): 4 kolom sejajar dengan Drag & Drop
          if (AppBreakpoints.isDesktop(width)) {
            return Padding(
              padding: EdgeInsets.fromLTRB(pad, pad, pad, AppSpacing.s20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: TaskStatus.values.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final status = entry.value;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: idx < TaskStatus.values.length - 1
                            ? AppSpacing.s12
                            : 0,
                      ),
                      child: _KanbanColumn(
                        status: status,
                        accent: _accentFor(status),
                        tasks: widget.notes.tasksByStatus(status),
                        canEdit: canEdit,
                        notes: widget.notes,
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          }

          // Tablet (768–1023 px): Grid 2 kolom x 2 baris dengan Drag & Drop
          if (AppBreakpoints.isTablet(width)) {
            return GridView.count(
              padding: EdgeInsets.fromLTRB(pad, pad, pad, 96),
              crossAxisCount: 2,
              crossAxisSpacing: AppSpacing.s12,
              mainAxisSpacing: AppSpacing.s12,
              childAspectRatio: 0.9,
              children: TaskStatus.values.map((status) {
                return _KanbanColumn(
                  status: status,
                  accent: _accentFor(status),
                  tasks: widget.notes.tasksByStatus(status),
                  canEdit: canEdit,
                  notes: widget.notes,
                );
              }).toList(),
            );
          }

          // Mobile (< 768 px): ChoiceChips 4 status + daftar kartu
          final selectedTasks = widget.notes.tasksByStatus(_mobileStatus);
          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.fromLTRB(pad, pad, pad, AppSpacing.s8),
                child: Row(
                  children: TaskStatus.values.map((st) {
                    final count = widget.notes.tasksByStatus(st).length;
                    final selected = _mobileStatus == st;
                    return Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.s8),
                      child: ChoiceChip(
                        label: Text('${st.label} ($count)'),
                        selected: selected,
                        onSelected: (_) => setState(() => _mobileStatus = st),
                      ),
                    );
                  }).toList(),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(pad, AppSpacing.s8, pad, 96),
                  children: selectedTasks.isEmpty
                      ? [
                          TudooCard(
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.s24,
                                ),
                                child: Text(
                                  'Tidak ada tugas di kolom ${_mobileStatus.label}.',
                                ),
                              ),
                            ),
                          ),
                        ]
                      : selectedTasks
                          .map(
                            (task) => _KanbanCard(
                              task: task,
                              canEdit: canEdit,
                              notes: widget.notes,
                              enableDrag: false,
                            ),
                          )
                          .toList(),
                ),
              ),
            ],
          );
        },
      );
    });
  }
}

class _KanbanColumn extends StatelessWidget {
  final TaskStatus status;
  final Color accent;
  final List<GroupTaskItem> tasks;
  final bool canEdit;
  final NotesController notes;

  const _KanbanColumn({
    required this.status,
    required this.accent,
    required this.tasks,
    required this.canEdit,
    required this.notes,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => canEdit,
      onAcceptWithDetails: (details) {
        notes.updateTaskStatus(details.data, status);
      },
      builder: (context, candidateData, _) {
        final isHovering = candidateData.isNotEmpty;
        return Container(
          decoration: BoxDecoration(
            color: isHovering
                ? accent.withValues(alpha: 0.14)
                : scheme.surfaceContainerHighest.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(
              color: isHovering ? AppTheme.primaryPurple : scheme.outlineVariant,
              width: isHovering ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s12,
                  AppSpacing.s12,
                  AppSpacing.s12,
                  AppSpacing.s8,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    Expanded(
                      child: Text(
                        status.label,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    TudooBadge(label: '${tasks.length}'),
                  ],
                ),
              ),
              Expanded(
                child: tasks.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.s16),
                          child: Text(
                            canEdit
                                ? 'Seret tugas ke sini'
                                : 'Belum ada tugas',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.s8,
                          AppSpacing.s4,
                          AppSpacing.s8,
                          AppSpacing.s12,
                        ),
                        itemCount: tasks.length,
                        itemBuilder: (context, index) => _KanbanCard(
                          task: tasks[index],
                          canEdit: canEdit,
                          notes: notes,
                          enableDrag: canEdit,
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _KanbanCard extends StatelessWidget {
  final GroupTaskItem task;
  final bool canEdit;
  final NotesController notes;
  final bool enableDrag;

  const _KanbanCard({
    required this.task,
    required this.canEdit,
    required this.notes,
    required this.enableDrag,
  });

  @override
  Widget build(BuildContext context) {
    final card = Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: TudooCard(
        padding: const EdgeInsets.all(AppSpacing.s12),
        onTap: () => Get.to(() => TaskDetailPage(taskId: task.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    task.judul,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                if (task.adaBukti)
                  const Icon(
                    Icons.attachment_rounded,
                    size: 16,
                    color: AppTheme.successInk,
                    semanticLabel: 'Memiliki lampiran',
                  ),
              ],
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
              spacing: AppSpacing.s4,
              runSpacing: AppSpacing.s4,
              children: [
                TudooBadge(label: task.penanggungJawab),
                task.prioritas == 'Tinggi'
                    ? TudooBadge.danger(task.prioritas)
                    : TudooBadge(label: task.prioritas),
                if (task.checklist.isNotEmpty)
                  TudooBadge(
                    label: '${task.checklistDoneCount}/${task.checklist.length}',
                    icon: Icons.fact_check_rounded,
                  ),
              ],
            ),
            if (canEdit) ...[
              const SizedBox(height: AppSpacing.s8),
              Wrap(
                spacing: AppSpacing.s4,
                runSpacing: AppSpacing.s4,
                children: TaskStatus.values
                    .where((s) => s != task.status)
                    .map(
                      (target) => ActionChip(
                        label: Text(
                          '→ ${target.label}',
                          style: const TextStyle(fontSize: 11.5),
                        ),
                        onPressed: () =>
                            notes.updateTaskStatus(task.id, target),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );

    if (!enableDrag) return card;

    return Draggable<String>(
      data: task.id,
      feedback: SizedBox(
        width: 240,
        child: Material(
          color: Colors.transparent,
          child: Opacity(opacity: 0.9, child: card),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.4, child: card),
      child: card,
    );
  }
}
