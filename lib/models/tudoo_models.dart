import '../config/app_constants.dart';

/// Status pengerjaan tugas pada Kanban Board (4 kolom) dan Manajemen Tugas.
enum TaskStatus {
  todo,
  inProgress,
  review,
  done;

  String get label {
    switch (this) {
      case TaskStatus.todo:
        return 'To Do';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.review:
        return 'Review';
      case TaskStatus.done:
        return 'Done';
    }
  }

  static TaskStatus fromString(String? value, {bool? fallbackSelesai}) {
    switch (value) {
      case 'todo':
      case 'To Do':
        return TaskStatus.todo;
      case 'inProgress':
      case 'In Progress':
        return TaskStatus.inProgress;
      case 'review':
      case 'Review':
        return TaskStatus.review;
      case 'done':
      case 'Done':
        return TaskStatus.done;
      default:
        return (fallbackSelesai ?? false) ? TaskStatus.done : TaskStatus.todo;
    }
  }
}

/// Sub-item checklist di dalam tugas.
class TaskChecklistItem {
  final String id;
  final String title;
  final bool isDone;

  const TaskChecklistItem({
    required this.id,
    required this.title,
    this.isDone = false,
  });

  TaskChecklistItem copyWith({String? title, bool? isDone}) {
    return TaskChecklistItem(
      id: id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isDone': isDone,
      };

  factory TaskChecklistItem.fromJson(Map<String, dynamic> json) {
    return TaskChecklistItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      isDone: json['isDone'] == true,
    );
  }
}

/// Hak akses anggota di dalam kelompok.
enum GroupAccessRole {
  admin,
  editor,
  viewer;

  String get label {
    switch (this) {
      case GroupAccessRole.admin:
        return 'Admin';
      case GroupAccessRole.editor:
        return 'Editor';
      case GroupAccessRole.viewer:
        return 'Viewer';
    }
  }

  bool get canEdit =>
      this == GroupAccessRole.admin || this == GroupAccessRole.editor;

  static GroupAccessRole fromString(String? value) {
    switch (value) {
      case 'admin':
      case 'Admin':
        return GroupAccessRole.admin;
      case 'viewer':
      case 'Viewer':
        return GroupAccessRole.viewer;
      default:
        return GroupAccessRole.editor;
    }
  }
}

/// Profil pengguna yang sedang masuk.
class UserProfile {
  final String fullName;
  final String email;
  final String roleTitle;
  final String bio;
  final String avatarId;
  final int dailyGoal;
  final bool remindersEnabled;

  const UserProfile({
    required this.fullName,
    required this.email,
    this.roleTitle = 'Anggota Tim',
    this.bio = 'Mengelola tugas kelompok di TUDOO.',
    this.avatarId = 'flo',
    this.dailyGoal = 3,
    this.remindersEnabled = true,
  });

  UserProfile copyWith({
    String? fullName,
    String? email,
    String? roleTitle,
    String? bio,
    String? avatarId,
    int? dailyGoal,
    bool? remindersEnabled,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      roleTitle: roleTitle ?? this.roleTitle,
      bio: bio ?? this.bio,
      avatarId: avatarId ?? this.avatarId,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'email': email,
        'roleTitle': roleTitle,
        'bio': bio,
        'avatarId': avatarId,
        'dailyGoal': dailyGoal,
        'remindersEnabled': remindersEnabled,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      fullName: json['fullName']?.toString() ?? 'Pengguna TUDOO',
      email: json['email']?.toString() ?? '',
      roleTitle: json['roleTitle']?.toString() ?? 'Anggota Tim',
      bio: json['bio']?.toString() ?? 'Mengelola tugas kelompok di TUDOO.',
      avatarId: json['avatarId']?.toString() ?? 'flo',
      dailyGoal: (json['dailyGoal'] is int)
          ? json['dailyGoal'] as int
          : int.tryParse(json['dailyGoal']?.toString() ?? '') ?? 3,
      remindersEnabled: json['remindersEnabled'] != false,
    );
  }
}

/// Misi harian gamifikasi TUDOO.
class DailyMission {
  final String id;
  final String title;
  final String description;
  final int xpReward;
  final int progress;
  final int target;
  final bool isClaimed;

  const DailyMission({
    required this.id,
    required this.title,
    required this.description,
    required this.xpReward,
    required this.progress,
    required this.target,
    this.isClaimed = false,
  });

  bool get isCompleted => progress >= target;

  double get ratio => target <= 0 ? 1.0 : (progress / target).clamp(0.0, 1.0);

  DailyMission copyWith({int? progress, bool? isClaimed}) {
    return DailyMission(
      id: id,
      title: title,
      description: description,
      xpReward: xpReward,
      progress: progress ?? this.progress,
      target: target,
      isClaimed: isClaimed ?? this.isClaimed,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'xpReward': xpReward,
        'progress': progress,
        'target': target,
        'isClaimed': isClaimed,
      };

  factory DailyMission.fromJson(Map<String, dynamic> json) {
    return DailyMission(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      xpReward: (json['xpReward'] as num?)?.toInt() ?? 20,
      progress: (json['progress'] as num?)?.toInt() ?? 0,
      target: (json['target'] as num?)?.toInt() ?? 1,
      isClaimed: json['isClaimed'] == true,
    );
  }
}

/// Lencana pencapaian (Achievement) pada layar Rewards.
class AchievementBadge {
  final String id;
  final String title;
  final String description;
  final String iconKey;
  final int xpReward;
  final bool unlocked;

  const AchievementBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.iconKey,
    required this.xpReward,
    this.unlocked = false,
  });

  AchievementBadge copyWith({bool? unlocked}) {
    return AchievementBadge(
      id: id,
      title: title,
      description: description,
      iconKey: iconKey,
      xpReward: xpReward,
      unlocked: unlocked ?? this.unlocked,
    );
  }
}

/// Model anggota dalam satu kelompok terisolasi.
class GroupMember {
  final String id;
  final String nama;
  final String email;
  final String nim;
  final String peran;
  final GroupAccessRole akses;

  const GroupMember({
    required this.id,
    required this.nama,
    required this.email,
    required this.nim,
    required this.peran,
    this.akses = GroupAccessRole.editor,
  });

  GroupMember copyWith({
    String? nama,
    String? email,
    String? nim,
    String? peran,
    GroupAccessRole? akses,
  }) {
    return GroupMember(
      id: id,
      nama: nama ?? this.nama,
      email: email ?? this.email,
      nim: nim ?? this.nim,
      peran: peran ?? this.peran,
      akses: akses ?? this.akses,
    );
  }

  AnggotaKelompok toAnggotaKelompok() =>
      AnggotaKelompok(nama: nama, nim: nim, peran: peran);

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'email': email,
        'nim': nim,
        'peran': peran,
        'akses': akses.name,
      };

  factory GroupMember.fromJson(Map<String, dynamic> json) {
    return GroupMember(
      id: json['id']?.toString() ?? '',
      nama: json['nama']?.toString() ?? 'Anggota',
      email: json['email']?.toString() ?? '',
      nim: json['nim']?.toString() ?? '-',
      peran: json['peran']?.toString() ?? 'Anggota',
      akses: GroupAccessRole.fromString(json['akses']?.toString()),
    );
  }
}

/// Jenis notifikasi di dalam kelompok.
enum AppNotificationType {
  deadline,
  newTask,
  statusChange,
  reminder;

  static AppNotificationType fromString(String? value) {
    switch (value) {
      case 'deadline':
        return AppNotificationType.deadline;
      case 'newTask':
        return AppNotificationType.newTask;
      case 'statusChange':
        return AppNotificationType.statusChange;
      default:
        return AppNotificationType.reminder;
    }
  }
}

/// Model notifikasi kelompok.
class AppNotificationItem {
  final String id;
  final String title;
  final String message;
  final AppNotificationType type;
  final String createdAtIso;
  final bool isRead;
  final String? taskId;

  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.createdAtIso,
    this.isRead = false,
    this.taskId,
  });

  AppNotificationItem copyWith({bool? isRead}) {
    return AppNotificationItem(
      id: id,
      title: title,
      message: message,
      type: type,
      createdAtIso: createdAtIso,
      isRead: isRead ?? this.isRead,
      taskId: taskId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'type': type.name,
        'createdAtIso': createdAtIso,
        'isRead': isRead,
        if (taskId != null) 'taskId': taskId,
      };

  factory AppNotificationItem.fromJson(Map<String, dynamic> json) {
    return AppNotificationItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      type: AppNotificationType.fromString(json['type']?.toString()),
      createdAtIso:
          json['createdAtIso']?.toString() ?? DateTime.now().toIso8601String(),
      isRead: json['isRead'] == true,
      taskId: json['taskId']?.toString(),
    );
  }
}

/// Data hari libur nasional dari REST API atau cache lokal.
class HolidayItem {
  final DateTime date;
  final String name;
  final bool isNational;

  const HolidayItem({
    required this.date,
    required this.name,
    this.isNational = true,
  });
}

/// Model kelompok kerja TUDOO (memisahkan tugas, anggota, dan notifikasi antar kelompok).
class TaskGroup {
  final String id;
  final String nama;
  final String deskripsi;
  final String inviteCode;
  final List<GroupMember> members;
  final List<Map<String, dynamic>> rawTasks;
  final List<AppNotificationItem> notifications;

  const TaskGroup({
    required this.id,
    required this.nama,
    required this.deskripsi,
    required this.inviteCode,
    required this.members,
    required this.rawTasks,
    required this.notifications,
  });

  String get inviteLink => 'https://tudoo.app/join/$inviteCode';

  TaskGroup copyWith({
    String? nama,
    String? deskripsi,
    List<GroupMember>? members,
    List<Map<String, dynamic>>? rawTasks,
    List<AppNotificationItem>? notifications,
  }) {
    return TaskGroup(
      id: id,
      nama: nama ?? this.nama,
      deskripsi: deskripsi ?? this.deskripsi,
      inviteCode: inviteCode,
      members: members ?? this.members,
      rawTasks: rawTasks ?? this.rawTasks,
      notifications: notifications ?? this.notifications,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'deskripsi': deskripsi,
        'inviteCode': inviteCode,
        'members': members.map((m) => m.toJson()).toList(),
        'rawTasks': rawTasks,
        'notifications': notifications.map((n) => n.toJson()).toList(),
      };

  factory TaskGroup.fromJson(Map<String, dynamic> json) {
    return TaskGroup(
      id: json['id']?.toString() ?? 'TD-0000',
      nama: json['nama']?.toString() ?? 'Kelompok Tugas',
      deskripsi: json['deskripsi']?.toString() ?? '',
      inviteCode: json['inviteCode']?.toString() ?? 'INV-TUDOO',
      members: (json['members'] as List<dynamic>? ?? [])
          .whereType<Map>()
          .map((e) => GroupMember.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      rawTasks: (json['rawTasks'] as List<dynamic>? ?? [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList(),
      notifications: (json['notifications'] as List<dynamic>? ?? [])
          .whereType<Map>()
          .map(
            (e) => AppNotificationItem.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
    );
  }
}
