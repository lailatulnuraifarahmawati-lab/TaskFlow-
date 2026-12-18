import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_theme.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/notes_controller.dart';
import '../../controllers/rewards_controller.dart';
import '../../models/tudoo_models.dart';
import '../../widgets/tudoo_ui.dart';
import '../task_detail_page.dart';

/// 04 — Dashboard: Greeting, XP, Streak, Daily Missions, dan Tugas Terdekat.
class DashboardView extends StatelessWidget {
  final AuthController auth;
  final NotesController notes;
  final RewardsController rewards;
  final VoidCallback onAddTask;
  final VoidCallback onOpenTasks;
  final VoidCallback onOpenKanban;
  final VoidCallback onOpenRewards;
  final VoidCallback onOpenGroupDashboard;

  const DashboardView({
    super.key,
    required this.auth,
    required this.notes,
    required this.rewards,
    required this.onAddTask,
    required this.onOpenTasks,
    required this.onOpenKanban,
    required this.onOpenRewards,
    required this.onOpenGroupDashboard,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final profile = auth.userProfile.value;
      final group = notes.activeGroup;
      final deadlines = notes.upcomingDeadlines.take(4).toList();
      final missions = rewards.dailyMissions;

      return LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final pad = AppBreakpoints.pagePadding(width);
          final isCompact = AppBreakpoints.isCompactMobile(width);
          final isTwoCol = width >= 700;

          return ListView(
            padding: EdgeInsets.fromLTRB(pad, pad, pad, 96),
            children: [
              // Greeting + Flo Banner
              Container(
                padding: EdgeInsets.all(
                  isCompact ? AppSpacing.s16 : AppSpacing.s20,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primaryPurple, AppTheme.darkPurple],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: AppSpacing.s8,
                            runSpacing: AppSpacing.s8,
                            children: [
                              TudooBadge(
                                label: group?.nama ?? 'Ruang Kerja',
                                icon: Icons.groups_rounded,
                                backgroundColor:
                                    AppTheme.white.withValues(alpha: 0.18),
                                foregroundColor: AppTheme.white,
                              ),
                              TudooBadge.xp('Level ${rewards.level}'),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s12),
                          Text(
                            'Halo, ${profile.fullName}!',
                            style: (isCompact
                                    ? Theme.of(context).textTheme.headlineSmall
                                    : Theme.of(context)
                                        .textTheme
                                        .headlineMedium)
                                ?.copyWith(color: AppTheme.white),
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Text(
                            'Selesaikan ${notes.pendingCount} tugas tersisa untuk menjaga streak ${rewards.streak.value} harimu.',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: AppTheme.white.withValues(alpha: 0.9),
                                ),
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          Wrap(
                            spacing: AppSpacing.s8,
                            runSpacing: AppSpacing.s8,
                            children: [
                              if (notes.canEditTasks)
                                FilledButton.icon(
                                  onPressed: onAddTask,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppTheme.white,
                                    foregroundColor: AppTheme.darkPurple,
                                  ),
                                  icon: const Icon(Icons.add_task_rounded),
                                  label: const Text('Tugas Baru'),
                                ),
                              OutlinedButton.icon(
                                onPressed: onOpenKanban,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppTheme.white,
                                  side: BorderSide(
                                    color:
                                        AppTheme.white.withValues(alpha: 0.6),
                                  ),
                                ),
                                icon: const Icon(Icons.view_kanban_rounded),
                                label: const Text('Board'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s16),

              // XP & Streak Row
              if (isTwoCol)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _XpLevelCard(
                        rewards: rewards,
                        onTap: onOpenRewards,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s16),
                    Expanded(
                      child: _StreakCard(
                        rewards: rewards,
                        onTap: onOpenRewards,
                      ),
                    ),
                  ],
                )
              else ...[
                _XpLevelCard(rewards: rewards, onTap: onOpenRewards),
                const SizedBox(height: AppSpacing.s12),
                _StreakCard(rewards: rewards, onTap: onOpenRewards),
              ],
              const SizedBox(height: AppSpacing.s16),

              // Daily Missions & Tugas Terdekat
              if (isTwoCol)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _DailyMissionsCard(
                        missions: missions,
                        onClaim: rewards.claimMission,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s16),
                    Expanded(
                      child: _UpcomingDeadlinesCard(
                        deadlines: deadlines,
                        onOpenTasks: onOpenTasks,
                        onOpenGroupDashboard: onOpenGroupDashboard,
                      ),
                    ),
                  ],
                )
              else ...[
                _DailyMissionsCard(
                  missions: missions,
                  onClaim: rewards.claimMission,
                ),
                const SizedBox(height: AppSpacing.s12),
                _UpcomingDeadlinesCard(
                  deadlines: deadlines,
                  onOpenTasks: onOpenTasks,
                  onOpenGroupDashboard: onOpenGroupDashboard,
                ),
              ],
            ],
          );
        },
      );
    });
  }
}

class _XpLevelCard extends StatelessWidget {
  final RewardsController rewards;
  final VoidCallback onTap;

  const _XpLevelCard({required this.rewards, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TudooCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.s8),
                decoration: BoxDecoration(
                  color: AppTheme.xpGold.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(AppRadius.button),
                ),
                child: const Icon(
                  Icons.star_rounded,
                  color: AppTheme.goldInk,
                  semanticLabel: 'Ikon XP',
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total XP',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      '${rewards.xp.value} XP · Level ${rewards.level}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: rewards.levelProgress,
              minHeight: 8,
              backgroundColor: AppTheme.softLavender,
              valueColor: const AlwaysStoppedAnimation(AppTheme.primaryPurple),
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            '${rewards.xpToNextLevel} XP lagi menuju Level ${rewards.level + 1}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  final RewardsController rewards;
  final VoidCallback onTap;

  const _StreakCard({required this.rewards, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const days = ['S', 'S', 'R', 'K', 'J', 'S', 'M'];
    return TudooCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.s8),
                decoration: BoxDecoration(
                  color: AppTheme.softLavender,
                  borderRadius: BorderRadius.circular(AppRadius.button),
                ),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: AppTheme.primaryPurple,
                  semanticLabel: 'Ikon Streak Harian',
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Streak Produktif',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      '${rewards.streak.value} Hari Berturut-turut',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
              TudooBadge.xp('Rekor ${rewards.bestStreak.value}h'),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (idx) {
              final active = idx < rewards.weekActivity.length &&
                  rewards.weekActivity[idx];
              return Column(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: active
                          ? AppTheme.primaryPurple
                          : AppTheme.softLavender,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      active
                          ? Icons.check_rounded
                          : Icons.circle_outlined,
                      size: 14,
                      color: active ? AppTheme.white : AppTheme.mutedText,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  Text(
                    days[idx],
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _DailyMissionsCard extends StatelessWidget {
  final List<DailyMission> missions;
  final ValueChanged<String> onClaim;

  const _DailyMissionsCard({
    required this.missions,
    required this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    return TudooCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.flag_circle_rounded, color: AppTheme.primaryPurple),
              SizedBox(width: AppSpacing.s8),
              Expanded(
                child: Text(
                  'Misi Harian',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          ...missions.map((m) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s12),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.s12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.input),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            m.title,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        TudooBadge.xp('+${m.xpReward} XP'),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      m.description,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: m.ratio,
                              minHeight: 7,
                              backgroundColor: AppTheme.white,
                              valueColor: AlwaysStoppedAnimation(
                                m.isCompleted
                                    ? AppTheme.success
                                    : AppTheme.primaryPurple,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Text(
                          '${m.progress}/${m.target}',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        if (m.isCompleted && !m.isClaimed) ...[
                          const SizedBox(width: AppSpacing.s8),
                          FilledButton(
                            onPressed: () => onClaim(m.id),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(44, 36),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s12,
                              ),
                            ),
                            child: const Text('Klaim'),
                          ),
                        ] else if (m.isClaimed) ...[
                          const SizedBox(width: AppSpacing.s8),
                          TudooBadge.success('Diklaim', icon: Icons.check_rounded),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _UpcomingDeadlinesCard extends StatelessWidget {
  final List<GroupTaskItem> deadlines;
  final VoidCallback onOpenTasks;
  final VoidCallback onOpenGroupDashboard;

  const _UpcomingDeadlinesCard({
    required this.deadlines,
    required this.onOpenTasks,
    required this.onOpenGroupDashboard,
  });

  @override
  Widget build(BuildContext context) {
    return TudooCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.event_available_rounded,
                color: AppTheme.primaryPurple,
              ),
              const SizedBox(width: AppSpacing.s8),
              const Expanded(
                child: Text(
                  'Tugas Terdekat',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
              TextButton(
                onPressed: onOpenTasks,
                child: const Text('Lihat Semua'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          if (deadlines.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.s20),
              child: Text('Semua tugas sudah selesai! Kerja bagus tim.'),
            )
          else
            ...deadlines.map((task) {
              final isHigh = task.prioritas == 'Tinggi';
              return ListTile(
                contentPadding: EdgeInsets.zero,
                onTap: () => Get.to(() => TaskDetailPage(taskId: task.id)),
                leading: CircleAvatar(
                  backgroundColor: isHigh
                      ? AppTheme.danger.withValues(alpha: 0.2)
                      : AppTheme.softLavender,
                  child: Icon(
                    Icons.assignment_rounded,
                    color: isHigh ? AppTheme.dangerInk : AppTheme.primaryPurple,
                    size: 20,
                  ),
                ),
                title: Text(
                  task.judul,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                subtitle: Text(
                  '${task.penanggungJawab} · ${task.status.label}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: TudooBadge(
                  label: task.tenggat,
                  backgroundColor: isHigh
                      ? AppTheme.danger.withValues(alpha: 0.2)
                      : AppTheme.softLavender,
                  foregroundColor:
                      isHigh ? AppTheme.dangerInk : AppTheme.darkPurple,
                ),
              );
            }),
          const SizedBox(height: AppSpacing.s8),
          OutlinedButton.icon(
            onPressed: onOpenGroupDashboard,
            icon: const Icon(Icons.analytics_rounded),
            label: const Text('Buka Dashboard Grup'),
          ),
        ],
      ),
    );
  }
}
