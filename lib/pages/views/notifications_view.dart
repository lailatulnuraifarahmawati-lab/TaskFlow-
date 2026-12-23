import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_theme.dart';
import '../../controllers/notes_controller.dart';
import '../../models/taskflow_models.dart';
import '../task_detail_page.dart';

/// Pusat Notifikasi Kelompok: pengingat deadline, tugas baru, perubahan status,
/// dan pengingat tugas belum selesai (Modul G).
class NotificationsView extends StatelessWidget {
  final NotesController notes;

  const NotificationsView({super.key, required this.notes});

  IconData _iconFor(AppNotificationType type) {
    switch (type) {
      case AppNotificationType.deadline:
        return Icons.alarm_rounded;
      case AppNotificationType.newTask:
        return Icons.add_task_rounded;
      case AppNotificationType.statusChange:
        return Icons.sync_alt_rounded;
      case AppNotificationType.reminder:
        return Icons.notifications_active_rounded;
    }
  }

  Color _colorFor(AppNotificationType type, ColorScheme scheme) {
    switch (type) {
      case AppNotificationType.deadline:
        return AppTheme.danger;
      case AppNotificationType.newTask:
        return scheme.primary;
      case AppNotificationType.statusChange:
        return AppTheme.success;
      case AppNotificationType.reminder:
        return AppTheme.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Obx(() {
      final items = notes.notifications;
      final unread = notes.unreadNotificationCount;

      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Notifikasi ($unread belum dibaca)',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: notes.refreshDeadlineReminders,
                    icon: const Icon(Icons.alarm_add_rounded, size: 17),
                    label: const Text('Cek Pengingat'),
                  ),
                  if (unread > 0)
                    TextButton(
                      onPressed: notes.markAllNotificationsRead,
                      child: const Text('Tandai Dibaca'),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('Belum ada notifikasi di kelompok ini.')),
              ),
            )
          else
            ...items.map((item) {
              final accent = _colorFor(item.type, colorScheme);
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                color: item.isRead
                    ? null
                    : colorScheme.primaryContainer.withValues(alpha: 0.35),
                child: ListTile(
                  onTap: () {
                    notes.markNotificationRead(item.id);
                    if (item.taskId != null &&
                        notes.findTaskById(item.taskId!) != null) {
                      Get.to(() => TaskDetailPage(taskId: item.taskId!));
                    }
                  },
                  leading: CircleAvatar(
                    backgroundColor: accent.withValues(alpha: 0.14),
                    child: Icon(_iconFor(item.type), color: accent, size: 20),
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: TextStyle(
                            fontWeight: item.isRead
                                ? FontWeight.w600
                                : FontWeight.w800,
                          ),
                        ),
                      ),
                      if (!item.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  subtitle: Text(item.message),
                ),
              );
            }),
        ],
      );
    });
  }
}
