import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../models/tudoo_models.dart';

/// Controller gamifikasi TUDOO: XP, level, streak harian, misi harian, dan achievement.
class RewardsController extends GetxController {
  static const String _prefRewardsKey = 'tudoo_rewards_v1';
  static const int xpPerLevel = 100;

  final GetStorage prefs;

  RewardsController({GetStorage? prefs}) : prefs = prefs ?? GetStorage();

  final xp = 65.obs;
  final streak = 3.obs;
  final bestStreak = 5.obs;
  final lastActiveDate = ''.obs;
  final weekActivity = <bool>[true, true, true, false, false, false, false].obs;
  final dailyMissions = <DailyMission>[].obs;
  final unlockedAchievementIds = <String>[].obs;

  int get level => (xp.value ~/ xpPerLevel) + 1;
  int get xpInCurrentLevel => xp.value % xpPerLevel;
  int get xpToNextLevel => xpPerLevel - xpInCurrentLevel;
  double get levelProgress => xpInCurrentLevel / xpPerLevel;

  List<AchievementBadge> get achievements {
    final unlocked = unlockedAchievementIds.toSet();
    return _catalog
        .map((badge) => badge.copyWith(unlocked: unlocked.contains(badge.id)))
        .toList();
  }

  int get unlockedCount => unlockedAchievementIds.length;

  static const List<AchievementBadge> _catalog = [
    AchievementBadge(
      id: 'a_first_done',
      title: 'Langkah Pertama',
      description: 'Selesaikan minimal 1 tugas kelompok.',
      iconKey: 'check',
      xpReward: 30,
    ),
    AchievementBadge(
      id: 'a_review',
      title: 'Siap Review',
      description: 'Kirim tugas ke kolom Review atau Done.',
      iconKey: 'review',
      xpReward: 20,
    ),
    AchievementBadge(
      id: 'a_proof',
      title: 'Bukti Autentik',
      description: 'Lampirkan foto bukti pengerjaan pada tugas.',
      iconKey: 'photo',
      xpReward: 25,
    ),
    AchievementBadge(
      id: 'a_team',
      title: 'Tim Solid',
      description: 'Buat kelompok baru atau gabung via kode undangan.',
      iconKey: 'group',
      xpReward: 25,
    ),
    AchievementBadge(
      id: 'a_streak',
      title: 'Api Semangat',
      description: 'Pertahankan streak produktif minimal 3 hari.',
      iconKey: 'streak',
      xpReward: 40,
    ),
    AchievementBadge(
      id: 'a_master',
      title: 'Bintang TUDOO',
      description: 'Kumpulkan total 200 XP bersama Flo.',
      iconKey: 'star',
      xpReward: 50,
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    _loadState();
  }

  void _loadState() {
    final raw = prefs.read<Map<dynamic, dynamic>>(_prefRewardsKey);
    if (raw != null) {
      xp.value = (raw['xp'] as num?)?.toInt() ?? 65;
      streak.value = (raw['streak'] as num?)?.toInt() ?? 3;
      bestStreak.value = (raw['bestStreak'] as num?)?.toInt() ?? 5;
      lastActiveDate.value = raw['lastActiveDate']?.toString() ?? '';

      final rawWeek = raw['weekActivity'];
      if (rawWeek is List && rawWeek.length == 7) {
        weekActivity.assignAll(rawWeek.map((e) => e == true).toList());
      }

      final rawMissions = raw['missions'];
      if (rawMissions is List && rawMissions.isNotEmpty) {
        dailyMissions.assignAll(
          rawMissions
              .whereType<Map>()
              .map((e) => DailyMission.fromJson(Map<String, dynamic>.from(e)))
              .toList(),
        );
      } else {
        dailyMissions.assignAll(_defaultMissions());
      }

      final rawUnlocked = raw['unlockedAchievements'];
      if (rawUnlocked is List) {
        unlockedAchievementIds.assignAll(
          rawUnlocked.map((e) => e.toString()).toList(),
        );
      } else {
        unlockedAchievementIds.assignAll(['a_first_done', 'a_streak']);
      }
      return;
    }

    dailyMissions.assignAll(_defaultMissions());
    unlockedAchievementIds.assignAll(['a_first_done', 'a_streak']);
    _persist();
  }

  List<DailyMission> _defaultMissions() => const [
        DailyMission(
          id: 'm_complete',
          title: 'Selesaikan 2 Tugas',
          description: 'Tandai atau pindahkan tugas ke Done.',
          xpReward: 30,
          progress: 1,
          target: 2,
        ),
        DailyMission(
          id: 'm_proof',
          title: 'Lampirkan Bukti Foto',
          description: 'Tambahkan foto lampiran pada detail tugas.',
          xpReward: 25,
          progress: 0,
          target: 1,
        ),
        DailyMission(
          id: 'm_checklist',
          title: 'Centang 2 Checklist',
          description: 'Selesaikan sub-tugas di detail pekerjaan.',
          xpReward: 20,
          progress: 1,
          target: 2,
        ),
      ];

  void _persist() {
    prefs.write(_prefRewardsKey, {
      'xp': xp.value,
      'streak': streak.value,
      'bestStreak': bestStreak.value,
      'lastActiveDate': lastActiveDate.value,
      'weekActivity': weekActivity.toList(),
      'missions': dailyMissions.map((m) => m.toJson()).toList(),
      'unlockedAchievements': unlockedAchievementIds.toList(),
    });
  }

  void _touchDailyActivity() {
    final today = DateTime.now();
    final todayIso = DateTime(today.year, today.month, today.day)
        .toIso8601String()
        .split('T')
        .first;
    final weekdayIdx = (today.weekday - 1).clamp(0, 6);
    if (!weekActivity[weekdayIdx]) {
      weekActivity[weekdayIdx] = true;
    }
    if (lastActiveDate.value != todayIso) {
      if (lastActiveDate.value.isNotEmpty) {
        streak.value += 1;
        if (streak.value > bestStreak.value) {
          bestStreak.value = streak.value;
        }
      }
      lastActiveDate.value = todayIso;
    }
    if (streak.value >= 3) {
      _unlockAchievement('a_streak');
    }
  }

  void awardXp(int amount) {
    if (amount <= 0) return;
    xp.value += amount;
    _touchDailyActivity();
    if (xp.value >= 200) {
      _unlockAchievement('a_master');
    }
    _persist();
  }

  void _incrementMission(String missionId) {
    final idx = dailyMissions.indexWhere((m) => m.id == missionId);
    if (idx == -1) return;
    final current = dailyMissions[idx];
    if (current.progress < current.target) {
      dailyMissions[idx] = current.copyWith(progress: current.progress + 1);
      _persist();
    }
  }

  void _unlockAchievement(String achievementId) {
    if (unlockedAchievementIds.contains(achievementId)) return;
    unlockedAchievementIds.add(achievementId);
    final match = _catalog.where((b) => b.id == achievementId);
    if (match.isNotEmpty) {
      xp.value += match.first.xpReward;
    }
    _persist();
  }

  void claimMission(String missionId) {
    final idx = dailyMissions.indexWhere((m) => m.id == missionId);
    if (idx == -1) return;
    final mission = dailyMissions[idx];
    if (!mission.isCompleted || mission.isClaimed) return;
    dailyMissions[idx] = mission.copyWith(isClaimed: true);
    awardXp(mission.xpReward);
  }

  void recordTaskCreated() {
    awardXp(10);
  }

  void recordTaskMovedToReview() {
    awardXp(10);
    _unlockAchievement('a_review');
  }

  void recordTaskCompleted() {
    awardXp(25);
    _incrementMission('m_complete');
    _unlockAchievement('a_first_done');
    _unlockAchievement('a_review');
  }

  void recordProofAttached() {
    awardXp(15);
    _incrementMission('m_proof');
    _unlockAchievement('a_proof');
  }

  void recordChecklistChecked() {
    awardXp(5);
    _incrementMission('m_checklist');
  }

  void recordGroupJoinedOrCreated() {
    awardXp(15);
    _unlockAchievement('a_team');
  }
}
