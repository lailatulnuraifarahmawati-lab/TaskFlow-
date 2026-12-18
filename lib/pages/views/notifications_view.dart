import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_theme.dart';
import '../../controllers/notes_controller.dart';
import '../../models/tudoo_models.dart';
import '../../widgets/tudoo_ui.dart';
import '../task_detail_page.dart';

/// Pusat Notifikasi Kelompok: pengingat deadline, tugas baru, perubahan status.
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

  Color _colorFor(AppNotificationType type) {
    switch (type) {
      case AppNotificationType.deadline:
        return AppTheme.dangerInk;
      case AppNotificationType.newTask:
        return AppTheme.primaryPurple;
      case AppNotificationType.statusChange:
        return AppTheme.successInk;
      case AppNotificationType.reminder:
        return AppTheme.infoInk;
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final pad = AppBreakpoints.pagePadding(width);

    return Obx(() {
      final items = notes.notifications;
      final unread = notes.unreadNotificationCount;

      return ListView(
        padding: EdgeInsets.fromLTRB(pad, pad, pad, 96),
        children: [
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Notifikasi ($unread belum dibaca)',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Wrap(
                spacing: AppSpacing.s8,
                children: [
                  OutlinedButton.icon(
                    onPressed: notes.refreshDeadlineReminders,
                    icon: const Icon(Icons.alarm_add_rounded),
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
          const SizedBox(height: AppSpacing.s12),
          if (items.isEmpty)
            const TudooCard(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.s20),
                  child: Text('Belum ada notifikasi di grup ini.'),
                ),
              ),
            )
          else
            ...items.map((item) {
              final accent = _colorFor(item.type);
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                child: TudooCard(
                  color: item.isRead ? null : AppTheme.softLavender,
                  onTap: () {
                    notes.markNotificationRead(item.id);
                    if (item.taskId != null &&
                        notes.findTaskById(item.taskId!) != null) {
                      Get.to(() => TaskDetailPage(taskId: item.taskId!));
                    }
                  },
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        backgroundColor: accent.withValues(alpha: 0.14),
                        child: Icon(_iconFor(item.type), color: accent),
                      ),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style:
                                        Theme.of(context).textTheme.titleSmall,
                                  ),
                                ),
                                if (!item.isRead)
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppTheme.primaryPurple,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.s4),
                            Text(
                              item.message,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      );
    });
  }
}
