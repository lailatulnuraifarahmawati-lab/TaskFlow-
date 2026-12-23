import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_theme.dart';
import '../../controllers/notes_controller.dart';
import '../../models/taskflow_models.dart';
import '../task_detail_page.dart';

/// Kanban Board responsif: 3 kolom berdampingan dengan drag-and-drop di Web,
/// serta tab kolom ringkas di Mobile (Modul E).
class KanbanView extends StatefulWidget {
  final NotesController notes;

  const KanbanView({super.key, required this.notes});

  @override
  State<KanbanView> createState() => _KanbanViewState();
}

class _KanbanViewState extends State<KanbanView> {
  TaskStatus _mobileStatus = TaskStatus.todo;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final canEdit = widget.notes.canEditTasks;

      return LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 820;

          if (isWide) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _KanbanColumn(
                      status: TaskStatus.todo,
                      accent: AppTheme.warning,
                      tasks: widget.notes.tasksByStatus(TaskStatus.todo),
                      canEdit: canEdit,
                      notes: widget.notes,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _KanbanColumn(
                      status: TaskStatus.inProgress,
                      accent: AppTheme.caramel,
                      tasks: widget.notes.tasksByStatus(TaskStatus.inProgress),
                      canEdit: canEdit,
                      notes: widget.notes,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _KanbanColumn(
                      status: TaskStatus.done,
                      accent: AppTheme.success,
                      tasks: widget.notes.tasksByStatus(TaskStatus.done),
                      canEdit: canEdit,
                      notes: widget.notes,
                    ),
                  ),
                ],
              ),
            );
          }

          // Tampilan mobile: pilih kolom dengan chip bar
          final selectedTasks = widget.notes.tasksByStatus(_mobileStatus);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Row(
                  children: TaskStatus.values.map((st) {
                    final count = widget.notes.tasksByStatus(st).length;
                    final selected = _mobileStatus == st;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: ChoiceChip(
                          label: Text(
                            '${st.label} ($count)',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                          selected: selected,
                          onSelected: (_) => setState(() => _mobileStatus = st),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
                  children: selectedTasks.isEmpty
                      ? [
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 40),
                            child: Center(
                              child: Text('Tidak ada tugas di kolom ini.'),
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
    final colorScheme = Theme.of(context).colorScheme;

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
                ? accent.withValues(alpha: 0.12)
                : colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isHovering ? accent : colorScheme.outlineVariant,
              width: isHovering ? 1.8 : 1.0,
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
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
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        status.label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${tasks.length}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: tasks.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            canEdit
                                ? 'Seret tugas ke sini'
                                : 'Belum ada tugas',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(10, 4, 10, 14),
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
    final colorScheme = Theme.of(context).colorScheme;
    final card = Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Get.to(() => TaskDetailPage(taskId: task.id)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      task.judul,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                  if (task.adaBukti)
                    const Icon(
                      Icons.photo_camera_back_rounded,
                      size: 16,
                      color: AppTheme.success,
                    ),
                ],
              ),
              if (task.deskripsi.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  task.deskripsi,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  _Badge(label: task.penanggungJawab),
                  _Badge(label: task.prioritas),
                  _Badge(label: task.tenggat),
                ],
              ),
              if (canEdit) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: TaskStatus.values
                      .where((s) => s != task.status)
                      .map(
                        (target) => ActionChip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            '-> ${target.label}',
                            style: const TextStyle(fontSize: 11),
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
      ),
    );

    if (!enableDrag) return card;

    return Draggable<String>(
      data: task.id,
      feedback: SizedBox(
        width: 260,
        child: Opacity(opacity: 0.9, child: card),
      ),
      childWhenDragging: Opacity(opacity: 0.4, child: card),
      child: card,
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;

  const _Badge({required this.label});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label, style: const TextStyle(fontSize: 11)),
    );
  }
}
