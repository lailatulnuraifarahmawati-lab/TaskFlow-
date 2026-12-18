import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_theme.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/rewards_controller.dart';
import '../../models/tudoo_models.dart';
import '../../widgets/flo_mascot.dart';
import '../../widgets/tudoo_ui.dart';

/// 12 — Rewards: Level, XP, Achievement, dan Streak.
class RewardsView extends StatelessWidget {
  final AuthController auth;
  final RewardsController rewards;

  const RewardsView({
    super.key,
    required this.auth,
    required this.rewards,
  });

  IconData _badgeIcon(String key) {
    switch (key) {
      case 'check':
        return Icons.check_circle_rounded;
      case 'review':
        return Icons.rate_review_rounded;
      case 'photo':
        return Icons.photo_camera_rounded;
      case 'group':
        return Icons.groups_rounded;
      case 'streak':
        return Icons.local_fire_department_rounded;
      case 'star':
      default:
        return Icons.workspace_premium_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final achievements = rewards.achievements;
      final missions = rewards.dailyMissions;
      final reduceMotion = auth.reduceMotion.value;

      return LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final pad = AppBreakpoints.pagePadding(width);
          final isCompact = AppBreakpoints.isCompactMobile(width);
          final badgeCols = width >= 900 ? 3 : (width >= 580 ? 2 : 1);

          return ListView(
            padding: EdgeInsets.fromLTRB(pad, pad, pad, 96),
            children: [
              // Hero Level & XP Card
              Container(
                padding: EdgeInsets.all(
                  isCompact ? AppSpacing.s16 : AppSpacing.s24,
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
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TudooBadge.xp('LEVEL ${rewards.level}'),
                          const SizedBox(height: AppSpacing.s12),
                          Text(
                            '${rewards.xp.value} XP Terkumpul',
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(color: AppTheme.white),
                          ),
                          const SizedBox(height: AppSpacing.s8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: rewards.levelProgress,
                              minHeight: 10,
                              backgroundColor:
                                  AppTheme.white.withValues(alpha: 0.25),
                              valueColor: const AlwaysStoppedAnimation(
                                AppTheme.xpGold,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s8),
                          Text(
                            '${rewards.xpToNextLevel} XP lagi untuk naik ke Level ${rewards.level + 1}',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: AppTheme.white.withValues(alpha: 0.9),
                                ),
                          ),
                        ],
                      ),
                    ),
                    if (!isCompact) ...[
                      const SizedBox(width: AppSpacing.s16),
                      FloMascot(
                        size: 92,
                        mood: FloMood.cheering,
                        reduceMotion: reduceMotion,
                        semanticLabel: 'Flo merayakan pencapaian XP Anda',
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s16),

              // Streak Summary
              TudooCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.local_fire_department_rounded,
                          color: AppTheme.primaryPurple,
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(
                          child: Text(
                            'Streak Aktif: ${rewards.streak.value} Hari',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        TudooBadge.xp('Terbaik: ${rewards.bestStreak.value}h'),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(7, (idx) {
                        const labels = [
                          'Sen',
                          'Sel',
                          'Rab',
                          'Kam',
                          'Jum',
                          'Sab',
                          'Min',
                        ];
                        final active = idx < rewards.weekActivity.length &&
                            rewards.weekActivity[idx];
                        return Column(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: active
                                    ? AppTheme.xpGold
                                    : AppTheme.softLavender,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                active
                                    ? Icons.star_rounded
                                    : Icons.circle_outlined,
                                size: 18,
                                color: active
                                    ? AppTheme.text
                                    : AppTheme.mutedText,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s4),
                            Text(
                              labels[idx],
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ],
                        );
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s20),

              // Misi Harian
              TudooSectionHeader(
                title: 'Misi Harian',
                subtitle: 'Selesaikan misi untuk memperoleh bonus XP.',
              ),
              const SizedBox(height: AppSpacing.s12),
              ...missions.map((m) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                  child: TudooCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.title,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              Text(
                                m.description,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: AppSpacing.s8),
                              LinearProgressIndicator(
                                value: m.ratio,
                                minHeight: 7,
                                backgroundColor: AppTheme.softLavender,
                                valueColor: AlwaysStoppedAnimation(
                                  m.isCompleted
                                      ? AppTheme.success
                                      : AppTheme.primaryPurple,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s12),
                        if (m.isClaimed)
                          TudooBadge.success('Selesai', icon: Icons.check_rounded)
                        else if (m.isCompleted)
                          FilledButton(
                            onPressed: () => rewards.claimMission(m.id),
                            child: Text('Klaim +${m.xpReward}'),
                          )
                        else
                          TudooBadge.xp('+${m.xpReward} XP'),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: AppSpacing.s16),

              // Achievements
              TudooSectionHeader(
                title:
                    'Achievement (${rewards.unlockedCount}/${achievements.length})',
                subtitle: 'Lencana yang terbuka dari aktivitas belajarmu.',
              ),
              const SizedBox(height: AppSpacing.s12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: badgeCols,
                crossAxisSpacing: AppSpacing.s12,
                mainAxisSpacing: AppSpacing.s12,
                childAspectRatio: badgeCols == 1 ? 2.6 : 1.75,
                children: achievements.map((badge) {
                  return _AchievementCard(
                    badge: badge,
                    icon: _badgeIcon(badge.iconKey),
                  );
                }).toList(),
              ),
            ],
          );
        },
      );
    });
  }
}

class _AchievementCard extends StatelessWidget {
  final AchievementBadge badge;
  final IconData icon;

  const _AchievementCard({required this.badge, required this.icon});

  @override
  Widget build(BuildContext context) {
    final unlocked = badge.unlocked;
    return TudooCard(
      color: unlocked ? AppTheme.softLavender : null,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: unlocked
                  ? AppTheme.xpGold
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadius.button),
            ),
            child: Icon(
              unlocked ? icon : Icons.lock_rounded,
              color: unlocked ? AppTheme.text : AppTheme.mutedText,
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  badge.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.s4),
                Text(
                  badge.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.s4),
                unlocked
                    ? TudooBadge.success('Terbuka · +${badge.xpReward} XP')
                    : TudooBadge(label: 'Hadiah +${badge.xpReward} XP'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
