  import 'dart:math';

  import 'package:get/get.dart';
  import 'package:get_storage/get_storage.dart';

<<<<<<< HEAD
  import '../config/app_constants.dart';
  import '../controllers/auth_controller.dart';
  import '../models/taskflow_models.dart';
  import '../services/holiday_service.dart';
=======
import '../config/app_constants.dart';
import '../controllers/auth_controller.dart';
import '../controllers/rewards_controller.dart';
import '../models/tudoo_models.dart';
import '../services/holiday_service.dart';
>>>>>>> 29b4f5c (tambah fitur ganti tema dan welcome screen)

  /// Ringkasan progres pengerjaan tugas per anggota kelompok.
  class MemberProgressReport {
    final String nama;
    final String peran;
    final int total;
    final int selesai;
    final int berbukti;


    const MemberProgressReport({
      required this.nama,
      required this.peran,
      required this.total,
      required this.selesai,
      required this.berbukti,
    });

<<<<<<< HEAD
    int get belumSelesai => total - selesai;
    double get rasio => total == 0 ? 0.0 : selesai / total;
    int get persen => (rasio * 100).round();
  }

  /// Model tugas & catatan kelompok pada Aplikasi TaskFlow.

  class GroupTaskItem {
    final String id;
    final String judul;
    final String deskripsi;
    final String penanggungJawab;
    final String prioritas;
    final String tenggat;
    final String? dueDateIso;
    final TaskStatus status;

    // Bukti foto dan lokasi GPS
    final String? buktiFotoBase64;
    final String? buktiCatatan;
    final String? buktiWaktu;
    final double? buktiLatitude;
    final double? buktiLongitude;
    final String? buktiAlamat;
=======
/// Model tugas & catatan kelompok pada Aplikasi TUDOO.
class GroupTaskItem {
  final String id;
  final String judul;
  final String deskripsi;
  final String penanggungJawab;
  final String prioritas;
  final String tenggat;
  final String? dueDateIso;
  final TaskStatus status;
  final String? buktiFotoBase64;
  final String? buktiCatatan;
  final String? buktiWaktu;
  final List<TaskChecklistItem> checklist;

  const GroupTaskItem({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.penanggungJawab,
    required this.prioritas,
    required this.tenggat,
    this.dueDateIso,
    this.status = TaskStatus.todo,
    this.buktiFotoBase64,
    this.buktiCatatan,
    this.buktiWaktu,
    this.checklist = const [],
  });

  bool get selesai => status == TaskStatus.done;

  bool get adaBukti =>
      buktiFotoBase64 != null && buktiFotoBase64!.trim().isNotEmpty;

  int get checklistDoneCount => checklist.where((c) => c.isDone).length;

  DateTime? get dueDate =>
      dueDateIso != null ? DateTime.tryParse(dueDateIso!) : null;

  GroupTaskItem copyWith({
    String? judul,
    String? deskripsi,
    String? penanggungJawab,
    String? prioritas,
    String? tenggat,
    String? dueDateIso,
    TaskStatus? status,
    bool? selesai,
    String? buktiFotoBase64,
    String? buktiCatatan,
    String? buktiWaktu,
    List<TaskChecklistItem>? checklist,
    bool clearProof = false,
  }) {
    final resolvedStatus = status ??
        (selesai != null
            ? (selesai ? TaskStatus.done : TaskStatus.todo)
            : this.status);

    return GroupTaskItem(
      id: id,
      judul: judul ?? this.judul,
      deskripsi: deskripsi ?? this.deskripsi,
      penanggungJawab: penanggungJawab ?? this.penanggungJawab,
      prioritas: prioritas ?? this.prioritas,
      tenggat: tenggat ?? this.tenggat,
      dueDateIso: dueDateIso ?? this.dueDateIso,
      status: resolvedStatus,
      buktiFotoBase64:
          clearProof ? null : (buktiFotoBase64 ?? this.buktiFotoBase64),
      buktiCatatan: clearProof ? null : (buktiCatatan ?? this.buktiCatatan),
      buktiWaktu: clearProof ? null : (buktiWaktu ?? this.buktiWaktu),
      checklist: checklist ?? this.checklist,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'judul': judul,
        'deskripsi': deskripsi,
        'penanggungJawab': penanggungJawab,
        'prioritas': prioritas,
        'tenggat': tenggat,
        if (dueDateIso != null) 'dueDateIso': dueDateIso,
        'status': status.name,
        'selesai': selesai,
        if (buktiFotoBase64 != null) 'buktiFotoBase64': buktiFotoBase64,
        if (buktiCatatan != null) 'buktiCatatan': buktiCatatan,
        if (buktiWaktu != null) 'buktiWaktu': buktiWaktu,
        if (checklist.isNotEmpty)
          'checklist': checklist.map((c) => c.toJson()).toList(),
      };

  factory GroupTaskItem.fromJson(Map<String, dynamic> json) {
    final bool? legacyDone = json['selesai'] is bool ? json['selesai'] as bool : null;
    final rawChecklist = json['checklist'];
    final parsedChecklist = (rawChecklist is List)
        ? rawChecklist
            .whereType<Map>()
            .map((e) => TaskChecklistItem.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <TaskChecklistItem>[];
    return GroupTaskItem(
      id: json['id']?.toString() ?? '',
      judul: json['judul']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString() ?? '',
      penanggungJawab: json['penanggungJawab']?.toString() ?? 'Tim Kelompok',
      prioritas: json['prioritas']?.toString() ?? 'Sedang',
      tenggat: json['tenggat']?.toString() ?? 'Minggu Ini',
      dueDateIso: json['dueDateIso']?.toString(),
      status: TaskStatus.fromString(
        json['status']?.toString(),
        fallbackSelesai: legacyDone,
      ),
      buktiFotoBase64: json['buktiFotoBase64']?.toString(),
      buktiCatatan: json['buktiCatatan']?.toString(),
      buktiWaktu: json['buktiWaktu']?.toString(),
      checklist: parsedChecklist,
    );
  }
}

/// Controller terpusat TUDOO: isolasi multi-kelompok, tugas & Kanban,
/// kalender + REST API hari libur, notifikasi, bukti foto, dan laporan progres.
class NotesController extends GetxController {
  static const String _prefGroupsKey = 'tudoo_groups_v1';
  static const String _prefActiveGroupIdKey = 'tudoo_active_group_id_v1';
>>>>>>> 29b4f5c (tambah fitur ganti tema dan welcome screen)

    const GroupTaskItem({
      required this.id,
      required this.judul,
      required this.deskripsi,
      required this.penanggungJawab,
      required this.prioritas,
      required this.tenggat,
      this.dueDateIso,
      this.status = TaskStatus.todo,
      this.buktiFotoBase64,
      this.buktiCatatan,
      this.buktiWaktu,
      this.buktiLatitude,
      this.buktiLongitude,
      this.buktiAlamat,
    });

    bool get selesai => status == TaskStatus.done;

    bool get adaBukti =>
        buktiFotoBase64 != null && buktiFotoBase64!.trim().isNotEmpty;

<<<<<<< HEAD
    bool get adaLokasi =>
        buktiLatitude != null && buktiLongitude != null;

    DateTime? get dueDate =>
        dueDateIso != null ? DateTime.tryParse(dueDateIso!) : null;
=======
  final selectedFilter = 'Semua'.obs; // Semua | To Do | In Progress | Review | Done
  final selectedPriority = 'Semua'.obs; // Semua | Tinggi | Sedang | Rendah
  final sortBy = 'newest'.obs; // newest | deadline | priority | title
  final searchQuery = ''.obs;

  RewardsController? get _rewards =>
      Get.isRegistered<RewardsController>() ? Get.find<RewardsController>() : null;

  final holidays = <HolidayItem>[].obs;
  final isLoadingHolidays = false.obs;
  final holidaySourceLabel = ''.obs;
  final holidayFromApi = false.obs;
>>>>>>> 29b4f5c (tambah fitur ganti tema dan welcome screen)

    GroupTaskItem copyWith({
      String? judul,
      String? deskripsi,
      String? penanggungJawab,
      String? prioritas,
      String? tenggat,
      String? dueDateIso,
      TaskStatus? status,
      bool? selesai,
      String? buktiFotoBase64,
      String? buktiCatatan,
      String? buktiWaktu,
      double? buktiLatitude,
      double? buktiLongitude,
      String? buktiAlamat,
      bool clearProof = false,
      bool clearLocation = false,
    }) {
      final resolvedStatus = status ??
          (selesai != null
              ? (selesai ? TaskStatus.done : TaskStatus.todo)
              : this.status);

      return GroupTaskItem(
        id: id,
        judul: judul ?? this.judul,
        deskripsi: deskripsi ?? this.deskripsi,
        penanggungJawab: penanggungJawab ?? this.penanggungJawab,
        prioritas: prioritas ?? this.prioritas,
        tenggat: tenggat ?? this.tenggat,
        dueDateIso: dueDateIso ?? this.dueDateIso,
        status: resolvedStatus,
        buktiFotoBase64:
            clearProof ? null : (buktiFotoBase64 ?? this.buktiFotoBase64),
        buktiCatatan:
            clearProof ? null : (buktiCatatan ?? this.buktiCatatan),
        buktiWaktu:
            clearProof ? null : (buktiWaktu ?? this.buktiWaktu),
        buktiLatitude:
            clearLocation ? null : (buktiLatitude ?? this.buktiLatitude),
        buktiLongitude:
            clearLocation ? null : (buktiLongitude ?? this.buktiLongitude),
        buktiAlamat:
            clearLocation ? null : (buktiAlamat ?? this.buktiAlamat),
      );
    }

    Map<String, dynamic> toJson() => {
          'id': id,
          'judul': judul,
          'deskripsi': deskripsi,
          'penanggungJawab': penanggungJawab,
          'prioritas': prioritas,
          'tenggat': tenggat,
          if (dueDateIso != null) 'dueDateIso': dueDateIso,
          'status': status.name,
          'selesai': selesai,
          if (buktiFotoBase64 != null)
            'buktiFotoBase64': buktiFotoBase64,
          if (buktiCatatan != null)
            'buktiCatatan': buktiCatatan,
          if (buktiWaktu != null)
            'buktiWaktu': buktiWaktu,
          if (buktiLatitude != null)
            'buktiLatitude': buktiLatitude,
          if (buktiLongitude != null)
            'buktiLongitude': buktiLongitude,
          if (buktiAlamat != null) 'buktiAlamat': buktiAlamat,
        };

    factory GroupTaskItem.fromJson(Map<String, dynamic> json) {
      final bool? legacyDone =
          json['selesai'] is bool ? json['selesai'] as bool : null;

      return GroupTaskItem(
        id: json['id']?.toString() ?? '',
        judul: json['judul']?.toString() ?? '',
        deskripsi: json['deskripsi']?.toString() ?? '',
        penanggungJawab:
            json['penanggungJawab']?.toString() ?? 'Tim Kelompok',
        prioritas: json['prioritas']?.toString() ?? 'Sedang',
        tenggat: json['tenggat']?.toString() ?? 'Minggu Ini',
        dueDateIso: json['dueDateIso']?.toString(),
        status: TaskStatus.fromString(
          json['status']?.toString(),
          fallbackSelesai: legacyDone,
        ),
        buktiFotoBase64: json['buktiFotoBase64']?.toString(),
        buktiCatatan: json['buktiCatatan']?.toString(),
        buktiWaktu: json['buktiWaktu']?.toString(),
        buktiLatitude: (json['buktiLatitude'] as num?)?.toDouble(),
        buktiLongitude: (json['buktiLongitude'] as num?)?.toDouble(),
        buktiAlamat: json['buktiAlamat']?.toString(),
      );
    }
  }


  /// Controller terpusat TaskFlow: isolasi multi-kelompok, tugas & Kanban,
  /// kalender + REST API hari libur, notifikasi, bukti foto, dan laporan progres.
  class NotesController extends GetxController {
    static const String _prefGroupsKey = 'taskflow_groups_v2';
    static const String _prefActiveGroupIdKey = 'taskflow_active_group_id_v2';

    final GetStorage prefs = GetStorage();
    final HolidayService holidayService;

    NotesController({HolidayService? holidayService})
        : holidayService = holidayService ?? HolidayService();

    final groups = <TaskGroup>[].obs;
    final activeGroupId = ''.obs;
    final tasks = <GroupTaskItem>[].obs;
    final notifications = <AppNotificationItem>[].obs;

    final selectedFilter = 'Semua'.obs; // Semua | To Do | In Progress | Done
    final searchQuery = ''.obs;

    final holidays = <HolidayItem>[].obs;
    final isLoadingHolidays = false.obs;
    final holidaySourceLabel = ''.obs;
    final holidayFromApi = false.obs;

    final isTestingApi = false.obs;
    final apiTestResult = Rxn<Map<String, dynamic>>();

    @override
    void onInit() {
      super.onInit();
      _loadGroups();
      loadHolidays(DateTime.now().year);
    }

    TaskGroup? get activeGroup {
      for (final g in groups) {
        if (g.id == activeGroupId.value) return g;
      }
      return groups.isNotEmpty ? groups.first : null;
    }

    List<GroupMember> get activeMembers => activeGroup?.members ?? const [];

    GroupAccessRole get currentUserAccess {
      final auth = Get.find<AuthController>();
      final email = auth.userEmail.value.trim().toLowerCase();
      for (final m in activeMembers) {
        if (m.email.isNotEmpty && m.email.toLowerCase() == email) {
          return m.akses;
        }
      }
      // Pemilik sesi default memiliki akses Admin agar demo/pengujian lancar.
      return GroupAccessRole.admin;
    }

    bool get canEditTasks => currentUserAccess.canEdit;

    void _loadGroups() {
      final stored = prefs.read<List<dynamic>>(_prefGroupsKey);
      if (stored != null && stored.isNotEmpty) {
        final parsed = stored
            .whereType<Map>()
<<<<<<< HEAD
            .map((e) => TaskGroup.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        if (parsed.isNotEmpty) {
          groups.assignAll(parsed);
          final savedActive = prefs.read<String>(_prefActiveGroupIdKey);
          final exists = parsed.any((g) => g.id == savedActive);
          activeGroupId.value = exists ? savedActive! : parsed.first.id;
          _hydrateActiveGroupData();
          return;
        }
=======
            .map((e) => GroupTaskItem.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : [
            GroupTaskItem(
              id: 't1',
              judul: 'Susun Rencana Proyek Mingguan',
              deskripsi:
                  'Menentukan target mingguan dan pembagian peran untuk setiap anggota tim.',
              penanggungJawab: memberAt(1),
              prioritas: 'Tinggi',
              tenggat: formatShortDate(DateTime.now().subtract(const Duration(days: 1))),
              dueDateIso: isoDaysFromNow(-1),
              status: TaskStatus.done,
              checklist: const [
                TaskChecklistItem(id: 'c1', title: 'Tentukan milestone utama', isDone: true),
                TaskChecklistItem(id: 'c2', title: 'Bagi tugas per anggota', isDone: true),
              ],
            ),
            GroupTaskItem(
              id: 't2',
              judul: 'Review Desain Antarmuka',
              deskripsi:
                  'Menyelaraskan tampilan dashboard, kartu tugas, dan alur navigasi.',
              penanggungJawab: memberAt(2),
              prioritas: 'Tinggi',
              tenggat: formatShortDate(DateTime.now()),
              dueDateIso: isoDaysFromNow(0),
              status: TaskStatus.review,
              checklist: const [
                TaskChecklistItem(id: 'c3', title: 'Cek kontras warna AA', isDone: true),
                TaskChecklistItem(id: 'c4', title: 'Validasi layout tablet', isDone: false),
              ],
            ),
            GroupTaskItem(
              id: 't3',
              judul: 'Finalisasi Dokumen Presentasi',
              deskripsi:
                  'Melengkapi ringkasan progres, lampiran hasil kerja, dan catatan revisi.',
              penanggungJawab: memberAt(0),
              prioritas: 'Tinggi',
              tenggat: formatShortDate(DateTime.now().add(const Duration(days: 1))),
              dueDateIso: isoDaysFromNow(1),
              status: TaskStatus.inProgress,
              checklist: const [
                TaskChecklistItem(id: 'c5', title: 'Ringkasan progres tim', isDone: true),
                TaskChecklistItem(id: 'c6', title: 'Lampiran screenshot', isDone: false),
              ],
            ),
            GroupTaskItem(
              id: 't4',
              judul: 'Koordinasi Pembagian Tugas Tim',
              deskripsi:
                  'Memastikan setiap anggota memiliki jadwal dan prioritas tugas yang jelas.',
              penanggungJawab: memberAt(3),
              prioritas: 'Sedang',
              tenggat: formatShortDate(DateTime.now().add(const Duration(days: 3))),
              dueDateIso: isoDaysFromNow(3),
              status: TaskStatus.todo,
            ),
          ];

    final initialGroup = TaskGroup(
      id: 'TD-1001',
      nama: 'Tim Utama TUDOO',
      deskripsi: 'Ruang kerja utama untuk kolaborasi dan manajemen tugas tim.',
      inviteCode: 'INV-TD1001',
      members: defaultMembers,
      rawTasks: initialTasks.map((t) => t.toJson()).toList(),
      notifications: _buildInitialNotifications(initialTasks),
    );

    groups.assignAll([initialGroup]);
    activeGroupId.value = initialGroup.id;
    _hydrateActiveGroupData();
    _persistGroups();
  }

  List<AppNotificationItem> _buildInitialNotifications(
    List<GroupTaskItem> sourceTasks,
  ) {
    final nowIso = DateTime.now().toIso8601String();
    final pending = sourceTasks.where((t) => !t.selesai).length;
    return [
      AppNotificationItem(
        id: 'n_welcome',
        title: 'Pengingat Tugas Belum Selesai',
        message: 'Masih ada $pending tugas yang perlu diselesaikan bersama tim.',
        type: AppNotificationType.reminder,
        createdAtIso: nowIso,
      ),
      if (sourceTasks.any((t) => !t.selesai && t.dueDate != null))
        AppNotificationItem(
          id: 'n_deadline',
          title: 'Deadline Terdekat',
          message:
              'Periksa tugas "${sourceTasks.firstWhere((t) => !t.selesai).judul}" yang mendekati tenggat.',
          type: AppNotificationType.deadline,
          createdAtIso: nowIso,
          taskId: sourceTasks.firstWhere((t) => !t.selesai).id,
        ),
    ];
  }

  void _hydrateActiveGroupData() {
    final group = activeGroup;
    if (group == null) {
      tasks.clear();
      notifications.clear();
      return;
    }

    tasks.assignAll(
      group.rawTasks.map((raw) => GroupTaskItem.fromJson(raw)).toList(),
    );
    notifications.assignAll(group.notifications);

    // Sinkronkan juga daftar anggota ke AuthController agar dialog/komponen lama tetap selaras.
    final auth = Get.find<AuthController>();
    auth.anggotaKelompok.assignAll(
      group.members.map((m) => m.toAnggotaKelompok()).toList(),
    );
  }

  void _commitActiveGroupState() {
    final idx = groups.indexWhere((g) => g.id == activeGroupId.value);
    if (idx == -1) return;
    groups[idx] = groups[idx].copyWith(
      rawTasks: tasks.map((t) => t.toJson()).toList(),
      notifications: notifications.toList(),
    );
    groups.refresh();
    _persistGroups();
  }

  void _persistGroups() {
    prefs.write(_prefGroupsKey, groups.map((g) => g.toJson()).toList());
    prefs.write(_prefActiveGroupIdKey, activeGroupId.value);
    // Jaga kompatibilitas kunci tugas lama untuk kelompok aktif.
    prefs.write(
      AppConstants.prefTasksKey,
      tasks.map((e) => e.toJson()).toList(),
    );
  }

  // --- Manajemen Kelompok (B) ---

  void switchGroup(String groupId) {
    if (activeGroupId.value == groupId) return;
    final exists = groups.any((g) => g.id == groupId);
    if (!exists) return;
    activeGroupId.value = groupId;
    _hydrateActiveGroupData();
    _persistGroups();
  }

  TaskGroup createGroup({
    required String nama,
    String? deskripsi,
  }) {
    final rand = Random();
    final numCode = 1000 + rand.nextInt(9000);
    final suffix = List.generate(
      4,
      (_) => 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'[rand.nextInt(32)],
    ).join();
    final groupId = 'TD-$numCode';
    final inviteCode = 'INV-$suffix';

    final auth = Get.find<AuthController>();
    final creatorName = auth.userProfile.value.fullName.trim().isNotEmpty
        ? auth.userProfile.value.fullName.trim()
        : (auth.userEmail.value.isNotEmpty ? auth.userEmail.value : 'Ketua');

    final creator = GroupMember(
      id: 'm_${DateTime.now().millisecondsSinceEpoch}',
      nama: creatorName,
      email: auth.userEmail.value,
      nim: '-',
      peran: 'Admin Kelompok',
      akses: GroupAccessRole.admin,
    );

    final newGroup = TaskGroup(
      id: groupId,
      nama: nama.trim(),
      deskripsi: (deskripsi ?? '').trim().isEmpty
          ? 'Kelompok kerja baru di TUDOO.'
          : deskripsi!.trim(),
      inviteCode: inviteCode,
      members: [creator],
      rawTasks: const [],
      notifications: [
        AppNotificationItem(
          id: 'n_${DateTime.now().millisecondsSinceEpoch}',
          title: 'Kelompok Baru Dibuat',
          message:
              'Kelompok "${nama.trim()}" siap digunakan dengan Group ID $groupId.',
          type: AppNotificationType.reminder,
          createdAtIso: DateTime.now().toIso8601String(),
        ),
      ],
    );

    groups.insert(0, newGroup);
    activeGroupId.value = newGroup.id;
    _hydrateActiveGroupData();
    _persistGroups();
    _rewards?.recordGroupJoinedOrCreated();
    return newGroup;
  }

  /// Bergabung ke kelompok menggunakan Group ID (TD-XXXX), kode undangan (INV-XXXX),
  /// atau link undangan (https://tudoo.app/join/INV-XXXX).
  TaskGroup? joinGroupByCodeOrLink(String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) return null;

    var token = trimmed;
    if (token.contains('/join/')) {
      token = token.split('/join/').last.split('?').first.trim();
    }
    final upperToken = token.toUpperCase();

    final auth = Get.find<AuthController>();
    final myEmail = auth.userEmail.value.trim();
    final myName = auth.userProfile.value.fullName.trim().isNotEmpty
        ? auth.userProfile.value.fullName.trim()
        : (myEmail.isNotEmpty ? myEmail : 'Anggota Baru');

    final existingIdx = groups.indexWhere(
      (g) =>
          g.id.toUpperCase() == upperToken ||
          g.inviteCode.toUpperCase() == upperToken,
    );

    if (existingIdx != -1) {
      final target = groups[existingIdx];
      final alreadyMember = target.members.any(
        (m) =>
            (myEmail.isNotEmpty &&
                m.email.toLowerCase() == myEmail.toLowerCase()) ||
            m.nama.toLowerCase() == myName.toLowerCase(),
      );
      if (!alreadyMember) {
        final updatedMembers = [
          ...target.members,
          GroupMember(
            id: 'm_${DateTime.now().millisecondsSinceEpoch}',
            nama: myName,
            email: myEmail,
            nim: '-',
            peran: 'Anggota Undangan',
            akses: GroupAccessRole.editor,
          ),
        ];
        groups[existingIdx] = target.copyWith(members: updatedMembers);
>>>>>>> 29b4f5c (tambah fitur ganti tema dan welcome screen)
      }

      // Inisialisasi kelompok bawaan dari data anggota & tugas sebelumnya.
      final auth = Get.find<AuthController>();
      final defaultMembers = auth.anggotaKelompok.asMap().entries.map((entry) {
        final idx = entry.key;
        final m = entry.value;
        return GroupMember(
          id: 'm_${idx + 1}',
          nama: m.nama,
          email: idx == 0 ? auth.userEmail.value : '',
          nim: m.nim,
          peran: m.peran,
          akses: idx == 0 ? GroupAccessRole.admin : GroupAccessRole.editor,
        );
      }).toList();

      final now = DateTime.now();
      String isoDaysFromNow(int days) {
        final d = DateTime(now.year, now.month, now.day).add(Duration(days: days));
        return d.toIso8601String().split('T').first;
      }

      String memberAt(int idx) =>
          idx < defaultMembers.length ? defaultMembers[idx].nama : 'Tim Kelompok';

      final legacyStoredTasks = prefs.read<List<dynamic>>(AppConstants.prefTasksKey);
      final initialTasks = (legacyStoredTasks != null && legacyStoredTasks.isNotEmpty)
          ? legacyStoredTasks
              .whereType<Map>()
              .map((e) => GroupTaskItem.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : [
              GroupTaskItem(
                id: 't1',
                judul: 'Implementasi Form Login & Validasi',
                deskripsi:
                    'Membuat Form + GlobalKey<FormState> untuk validasi email & password kuat.',
                penanggungJawab: memberAt(1),
                prioritas: 'Tinggi',
                tenggat: formatShortDate(DateTime.now().subtract(const Duration(days: 1))),
                dueDateIso: isoDaysFromNow(-1),
                status: TaskStatus.done,
              ),
              GroupTaskItem(
                id: 't2',
                judul: 'Integrasi POST Login ke reqres.in',
                deskripsi:
                    'Mengirim kredensial ke REST API dan menerima token autentikasi.',
                penanggungJawab: memberAt(2),
                prioritas: 'Tinggi',
                tenggat: formatShortDate(DateTime.now()),
                dueDateIso: isoDaysFromNow(0),
                status: TaskStatus.done,
              ),
              GroupTaskItem(
                id: 't3',
                judul: 'Simpan Token di FlutterSecureStorage',
                deskripsi:
                    'Mengamankan token login secara terenkripsi agar tidak tersimpan plain text.',
                penanggungJawab: memberAt(0),
                prioritas: 'Tinggi',
                tenggat: formatShortDate(DateTime.now().add(const Duration(days: 1))),
                dueDateIso: isoDaysFromNow(1),
                status: TaskStatus.inProgress,
              ),
              GroupTaskItem(
                id: 't4',
                judul: 'Proteksi Halaman dengan AuthMiddleware',
                deskripsi:
                    'Mencegah akses langsung ke /catatan tanpa status login aktif.',
                penanggungJawab: memberAt(3),
                prioritas: 'Sedang',
                tenggat: formatShortDate(DateTime.now().add(const Duration(days: 3))),
                dueDateIso: isoDaysFromNow(3),
                status: TaskStatus.todo,
              ),
            ];

      final initialGroup = TaskGroup(
        id: 'TF-1101',
        nama: 'Kelompok Mobile P11',
        deskripsi: 'Workspace utama tugas & catatan kelompok Pertemuan 11.',
        inviteCode: 'INV-TF1101',
        members: defaultMembers,
        rawTasks: initialTasks.map((t) => t.toJson()).toList(),
        notifications: _buildInitialNotifications(initialTasks),
      );

      groups.assignAll([initialGroup]);
      activeGroupId.value = initialGroup.id;
      _hydrateActiveGroupData();
      _persistGroups();
    }

<<<<<<< HEAD
    List<AppNotificationItem> _buildInitialNotifications(
      List<GroupTaskItem> sourceTasks,
    ) {
      final nowIso = DateTime.now().toIso8601String();
      final pending = sourceTasks.where((t) => !t.selesai).length;
      return [
        AppNotificationItem(
          id: 'n_welcome',
          title: 'Pengingat Tugas Belum Selesai',
          message: 'Masih ada $pending tugas yang perlu diselesaikan bersama tim.',
          type: AppNotificationType.reminder,
          createdAtIso: nowIso,
        ),
        if (sourceTasks.any((t) => !t.selesai && t.dueDate != null))
          AppNotificationItem(
            id: 'n_deadline',
            title: 'Deadline Terdekat',
            message:
                'Periksa tugas "${sourceTasks.firstWhere((t) => !t.selesai).judul}" yang mendekati tenggat.',
            type: AppNotificationType.deadline,
            createdAtIso: nowIso,
            taskId: sourceTasks.firstWhere((t) => !t.selesai).id,
          ),
      ];
    }
=======
    // Jika kode/link berasal dari kelompok lain (simulasi sinkronisasi lintas perangkat)
    if (upperToken.startsWith('INV-') || upperToken.startsWith('TD-')) {
      final groupId = upperToken.startsWith('TD-')
          ? upperToken
          : 'TD-${upperToken.replaceFirst('INV-', '')}';
      final inviteCode = upperToken.startsWith('INV-')
          ? upperToken
          : 'INV-${upperToken.replaceFirst('TD-', '')}';
>>>>>>> 29b4f5c (tambah fitur ganti tema dan welcome screen)

    void _hydrateActiveGroupData() {
      final group = activeGroup;
      if (group == null) {
        tasks.clear();
        notifications.clear();
        return;
      }

      tasks.assignAll(
        group.rawTasks.map((raw) => GroupTaskItem.fromJson(raw)).toList(),
      );
      notifications.assignAll(group.notifications);

      // Sinkronkan juga daftar anggota ke AuthController agar dialog/komponen lama tetap selaras.
      final auth = Get.find<AuthController>();
      auth.anggotaKelompok.assignAll(
        group.members.map((m) => m.toAnggotaKelompok()).toList(),
      );
    }

    void _commitActiveGroupState() {
      final idx = groups.indexWhere((g) => g.id == activeGroupId.value);
      if (idx == -1) return;
      groups[idx] = groups[idx].copyWith(
        rawTasks: tasks.map((t) => t.toJson()).toList(),
        notifications: notifications.toList(),
      );
      groups.refresh();
      _persistGroups();
    }

    void _persistGroups() {
      prefs.write(_prefGroupsKey, groups.map((g) => g.toJson()).toList());
      prefs.write(_prefActiveGroupIdKey, activeGroupId.value);
      // Jaga kompatibilitas kunci tugas lama untuk kelompok aktif.
      prefs.write(
        AppConstants.prefTasksKey,
        tasks.map((e) => e.toJson()).toList(),
      );
    }

    // --- Manajemen Kelompok (B) ---

    void switchGroup(String groupId) {
      if (activeGroupId.value == groupId) return;
      final exists = groups.any((g) => g.id == groupId);
      if (!exists) return;
      activeGroupId.value = groupId;
      _hydrateActiveGroupData();
      _persistGroups();
    }

    TaskGroup createGroup({
      required String nama,
      String? deskripsi,
    }) {
      final rand = Random();
      final numCode = 1000 + rand.nextInt(9000);
      final suffix = List.generate(
        4,
        (_) => 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'[rand.nextInt(32)],
      ).join();
      final groupId = 'TF-$numCode';
      final inviteCode = 'INV-$suffix';

      final auth = Get.find<AuthController>();
      final creatorName = auth.userProfile.value.fullName.trim().isNotEmpty
          ? auth.userProfile.value.fullName.trim()
          : (auth.userEmail.value.isNotEmpty ? auth.userEmail.value : 'Ketua');

      final creator = GroupMember(
        id: 'm_${DateTime.now().millisecondsSinceEpoch}',
        nama: creatorName,
        email: auth.userEmail.value,
        nim: '-',
        peran: 'Admin Kelompok',
        akses: GroupAccessRole.admin,
      );

      final newGroup = TaskGroup(
        id: groupId,
        nama: nama.trim(),
        deskripsi: (deskripsi ?? '').trim().isEmpty
            ? 'Kelompok kerja baru di TaskFlow.'
            : deskripsi!.trim(),
        inviteCode: inviteCode,
<<<<<<< HEAD
        members: [creator],
        rawTasks: const [],
=======
        members: [
          GroupMember(
            id: 'm_owner',
            nama: 'Admin ($groupId)',
            email: 'admin@tudoo.app',
            nim: '-',
            peran: 'Admin Kelompok',
            akses: GroupAccessRole.admin,
          ),
          GroupMember(
            id: 'm_${DateTime.now().millisecondsSinceEpoch}',
            nama: myName,
            email: myEmail,
            nim: '-',
            peran: 'Anggota',
            akses: GroupAccessRole.editor,
          ),
        ],
        rawTasks: [
          GroupTaskItem(
            id: 't_join_${DateTime.now().millisecondsSinceEpoch}',
            judul: 'Koordinasi Awal Kelompok $groupId',
            deskripsi: 'Menyamakan pembagian tugas setelah bergabung via undangan.',
            penanggungJawab: myName,
            prioritas: 'Sedang',
            tenggat: formatShortDate(DateTime.now().add(const Duration(days: 2))),
            dueDateIso: DateTime.now()
                .add(const Duration(days: 2))
                .toIso8601String()
                .split('T')
                .first,
            status: TaskStatus.todo,
          ).toJson(),
        ],
>>>>>>> 29b4f5c (tambah fitur ganti tema dan welcome screen)
        notifications: [
          AppNotificationItem(
            id: 'n_${DateTime.now().millisecondsSinceEpoch}',
            title: 'Kelompok Baru Dibuat',
            message:
                'Kelompok "${nama.trim()}" siap digunakan dengan Group ID $groupId.',
            type: AppNotificationType.reminder,
            createdAtIso: DateTime.now().toIso8601String(),
          ),
        ],
      );

      groups.insert(0, newGroup);
      activeGroupId.value = newGroup.id;
      _hydrateActiveGroupData();
      _persistGroups();
<<<<<<< HEAD
      return newGroup;
=======
      _rewards?.recordGroupJoinedOrCreated();
      return joinedGroup;
>>>>>>> 29b4f5c (tambah fitur ganti tema dan welcome screen)
    }

    /// Bergabung ke kelompok menggunakan Group ID (TF-XXXX), kode undangan (INV-XXXX),
    /// atau link undangan (https://taskflow.app/join/INV-XXXX).
    TaskGroup? joinGroupByCodeOrLink(String rawInput) {
      final trimmed = rawInput.trim();
      if (trimmed.isEmpty) return null;

      var token = trimmed;
      if (token.contains('/join/')) {
        token = token.split('/join/').last.split('?').first.trim();
      }
      final upperToken = token.toUpperCase();

<<<<<<< HEAD
=======
  void updateMemberAccess(String memberId, GroupAccessRole newAccess) {
    final idx = groups.indexWhere((g) => g.id == activeGroupId.value);
    if (idx == -1) return;
    final updated = groups[idx]
        .members
        .map((m) => m.id == memberId ? m.copyWith(akses: newAccess) : m)
        .toList();
    groups[idx] = groups[idx].copyWith(members: updated);
    _hydrateActiveGroupData();
    _persistGroups();
  }

  void removeMember(String memberId) {
    final idx = groups.indexWhere((g) => g.id == activeGroupId.value);
    if (idx == -1 || groups[idx].members.length <= 1) return;
    final updated =
        groups[idx].members.where((m) => m.id != memberId).toList();
    groups[idx] = groups[idx].copyWith(members: updated);
    _hydrateActiveGroupData();
    _persistGroups();
  }

  // --- Filter & Ringkasan Tugas (C, D, E, I) ---

  List<GroupTaskItem> get filteredTasks {
    final query = searchQuery.value.trim().toLowerCase();
    final priority = selectedPriority.value;
    final list = tasks.where((t) {
      final matchesFilter = switch (selectedFilter.value) {
        'To Do' || 'Proses' => t.status == TaskStatus.todo,
        'In Progress' => t.status == TaskStatus.inProgress,
        'Review' => t.status == TaskStatus.review,
        'Done' || 'Selesai' => t.status == TaskStatus.done,
        _ => true,
      };
      if (!matchesFilter) return false;
      if (priority != 'Semua' && t.prioritas != priority) return false;
      if (query.isEmpty) return true;
      return t.judul.toLowerCase().contains(query) ||
          t.deskripsi.toLowerCase().contains(query) ||
          t.penanggungJawab.toLowerCase().contains(query);
    }).toList();

    int priorityRank(String p) => switch (p) {
          'Tinggi' => 0,
          'Sedang' => 1,
          _ => 2,
        };

    switch (sortBy.value) {
      case 'deadline':
        list.sort((a, b) {
          final da = a.dueDate;
          final db = b.dueDate;
          if (da == null && db == null) return 0;
          if (da == null) return 1;
          if (db == null) return -1;
          return da.compareTo(db);
        });
        break;
      case 'priority':
        list.sort((a, b) => priorityRank(a.prioritas).compareTo(priorityRank(b.prioritas)));
        break;
      case 'title':
        list.sort((a, b) => a.judul.toLowerCase().compareTo(b.judul.toLowerCase()));
        break;
      case 'newest':
      default:
        break;
    }
    return list;
  }

  List<GroupTaskItem> tasksByStatus(TaskStatus status) =>
      tasks.where((t) => t.status == status).toList();

  int get todoCount => tasks.where((t) => t.status == TaskStatus.todo).length;
  int get inProgressCount =>
      tasks.where((t) => t.status == TaskStatus.inProgress).length;
  int get reviewCount => tasks.where((t) => t.status == TaskStatus.review).length;
  int get completedCount =>
      tasks.where((t) => t.status == TaskStatus.done).length;
  int get pendingCount => tasks.length - completedCount;
  int get proofCount => tasks.where((t) => t.adaBukti).length;

  double get completionRatio =>
      tasks.isEmpty ? 0.0 : completedCount / tasks.length;
  int get completionPercent => (completionRatio * 100).round();

  List<GroupTaskItem> get upcomingDeadlines {
    final pending = tasks.where((t) => !t.selesai).toList();
    pending.sort((a, b) {
      final da = a.dueDate;
      final db = b.dueDate;
      if (da == null && db == null) return 0;
      if (da == null) return 1;
      if (db == null) return -1;
      return da.compareTo(db);
    });
    return pending;
  }

  GroupTaskItem? findTaskById(String id) {
    for (final t in tasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  List<MemberProgressReport> memberProgressReports(
    List<AnggotaKelompok> members,
  ) {
    final map = <String, MemberProgressReport>{};
    for (final m in members) {
      map[m.nama] = MemberProgressReport(
        nama: m.nama,
        peran: m.peran,
        total: 0,
        selesai: 0,
        berbukti: 0,
      );
    }

    for (final task in tasks) {
      final existing = map[task.penanggungJawab];
      final role = existing?.peran ?? 'Anggota';
      map[task.penanggungJawab] = MemberProgressReport(
        nama: task.penanggungJawab,
        peran: role,
        total: (existing?.total ?? 0) + 1,
        selesai: (existing?.selesai ?? 0) + (task.selesai ? 1 : 0),
        berbukti: (existing?.berbukti ?? 0) + (task.adaBukti ? 1 : 0),
      );
    }

    return map.values.toList();
  }

  // --- CRUD Tugas & Notifikasi Otomatis (D, E, G, H) ---

  void addTask({
    required String judul,
    required String deskripsi,
    required String penanggungJawab,
    required String prioritas,
    required String tenggat,
    DateTime? dueDate,
    TaskStatus status = TaskStatus.todo,
    String? buktiFotoBase64,
    String? buktiCatatan,
    List<TaskChecklistItem> checklist = const [],
  }) {
    final hasProof =
        buktiFotoBase64 != null && buktiFotoBase64.trim().isNotEmpty;
    final dueIso = dueDate != null
        ? DateTime(dueDate.year, dueDate.month, dueDate.day)
            .toIso8601String()
            .split('T')
            .first
        : null;
    final displayDue = tenggat.trim().isNotEmpty
        ? tenggat.trim()
        : (dueDate != null ? formatShortDate(dueDate) : 'Minggu Ini');

    final item = GroupTaskItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      judul: judul.trim(),
      deskripsi: deskripsi.trim(),
      penanggungJawab: penanggungJawab,
      prioritas: prioritas,
      tenggat: displayDue,
      dueDateIso: dueIso,
      status: status,
      buktiFotoBase64: hasProof ? buktiFotoBase64 : null,
      buktiCatatan: hasProof && (buktiCatatan?.trim().isNotEmpty ?? false)
          ? buktiCatatan!.trim()
          : null,
      buktiWaktu: hasProof ? _formatNow() : null,
      checklist: checklist,
    );
    tasks.insert(0, item);
    _pushNotification(
      title: 'Tugas Baru Ditambahkan',
      message: '"${item.judul}" ditugaskan ke ${item.penanggungJawab}.',
      type: AppNotificationType.newTask,
      taskId: item.id,
    );
    _commitActiveGroupState();
    _rewards?.recordTaskCreated();
    if (hasProof) _rewards?.recordProofAttached();
  }

  void editTask(
    String id, {
    required String judul,
    required String deskripsi,
    required String penanggungJawab,
    required String prioritas,
    required String tenggat,
    DateTime? dueDate,
    TaskStatus? status,
  }) {
    final index = tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;
    final current = tasks[index];
    final dueIso = dueDate != null
        ? DateTime(dueDate.year, dueDate.month, dueDate.day)
            .toIso8601String()
            .split('T')
            .first
        : current.dueDateIso;

    tasks[index] = current.copyWith(
      judul: judul.trim(),
      deskripsi: deskripsi.trim(),
      penanggungJawab: penanggungJawab,
      prioritas: prioritas,
      tenggat: tenggat.trim().isEmpty ? current.tenggat : tenggat.trim(),
      dueDateIso: dueIso,
      status: status ?? current.status,
    );
    _commitActiveGroupState();
  }

  void updateTaskStatus(String id, TaskStatus newStatus) {
    final index = tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;
    final current = tasks[index];
    if (current.status == newStatus) return;
    tasks[index] = current.copyWith(status: newStatus);
    _pushNotification(
      title: 'Status Tugas Diperbarui',
      message: '"${current.judul}" pindah ke ${newStatus.label}.',
      type: AppNotificationType.statusChange,
      taskId: current.id,
    );
    _commitActiveGroupState();
    if (newStatus == TaskStatus.done) {
      _rewards?.recordTaskCompleted();
    } else if (newStatus == TaskStatus.review) {
      _rewards?.recordTaskMovedToReview();
    }
  }

  void toggleTaskStatus(String id) {
    final index = tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;
    final current = tasks[index];
    final nextStatus =
        current.selesai ? TaskStatus.todo : TaskStatus.done;
    updateTaskStatus(id, nextStatus);
  }

  void addChecklistItem(String taskId, String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    final index = tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;
    final current = tasks[index];
    final nextItem = TaskChecklistItem(
      id: 'chk_${DateTime.now().microsecondsSinceEpoch}',
      title: trimmed,
    );
    tasks[index] = current.copyWith(checklist: [...current.checklist, nextItem]);
    _commitActiveGroupState();
  }

  void toggleChecklistItem(String taskId, String itemId) {
    final index = tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;
    final current = tasks[index];
    bool becameDone = false;
    final updated = current.checklist.map((item) {
      if (item.id != itemId) return item;
      becameDone = !item.isDone;
      return item.copyWith(isDone: becameDone);
    }).toList();
    tasks[index] = current.copyWith(checklist: updated);
    _commitActiveGroupState();
    if (becameDone) {
      _rewards?.recordChecklistChecked();
    }
  }

  void removeChecklistItem(String taskId, String itemId) {
    final index = tasks.indexWhere((t) => t.id == taskId);
    if (index == -1) return;
    final current = tasks[index];
    tasks[index] = current.copyWith(
      checklist: current.checklist.where((item) => item.id != itemId).toList(),
    );
    _commitActiveGroupState();
  }

  void attachProof(
    String id, {
    required String base64Image,
    String? catatan,
  }) {
    final index = tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;
    final current = tasks[index];
    final cleanNote = catatan?.trim();
    tasks[index] = current.copyWith(
      buktiFotoBase64: base64Image,
      buktiCatatan: (cleanNote != null && cleanNote.isNotEmpty)
          ? cleanNote
          : 'Foto bukti pengerjaan',
      buktiWaktu: _formatNow(),
    );
    _commitActiveGroupState();
    _rewards?.recordProofAttached();
  }

  void removeProof(String id) {
    final index = tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;
    tasks[index] = tasks[index].copyWith(clearProof: true);
    _commitActiveGroupState();
  }

  void deleteTask(String id) {
    tasks.removeWhere((t) => t.id == id);
    _commitActiveGroupState();
  }

  // --- Notifikasi (G) ---

  int get unreadNotificationCount =>
      notifications.where((n) => !n.isRead).length;

  void _pushNotification({
    required String title,
    required String message,
    required AppNotificationType type,
    String? taskId,
  }) {
    notifications.insert(
      0,
      AppNotificationItem(
        id: 'n_${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        message: message,
        type: type,
        createdAtIso: DateTime.now().toIso8601String(),
        taskId: taskId,
      ),
    );
    if (notifications.length > 30) {
      notifications.removeRange(30, notifications.length);
    }
  }

  void markNotificationRead(String id) {
    final idx = notifications.indexWhere((n) => n.id == id);
    if (idx == -1) return;
    notifications[idx] = notifications[idx].copyWith(isRead: true);
    _commitActiveGroupState();
  }

  void markAllNotificationsRead() {
    notifications.assignAll(
      notifications.map((n) => n.copyWith(isRead: true)).toList(),
    );
    _commitActiveGroupState();
  }

  void refreshDeadlineReminders() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final urgent = tasks.where((t) {
      if (t.selesai || t.dueDate == null) return false;
      final diff = t.dueDate!.difference(today).inDays;
      return diff <= 2;
    }).toList();

    if (urgent.isNotEmpty) {
      _pushNotification(
        title: 'Pengingat Deadline (${urgent.length} tugas)',
        message: urgent
            .take(3)
            .map((t) => '${t.judul} (${t.tenggat})')
            .join(', '),
        type: AppNotificationType.deadline,
        taskId: urgent.first.id,
      );
    } else if (pendingCount > 0) {
      _pushNotification(
        title: 'Pengingat Tugas Belum Selesai',
        message: 'Terdapat $pendingCount tugas kelompok yang masih perlu diselesaikan.',
        type: AppNotificationType.reminder,
      );
    }
    _commitActiveGroupState();
  }

  // --- Kalender & Hari Libur REST API (F) ---

  Future<void> loadHolidays(int year) async {
    isLoadingHolidays.value = true;
    try {
      final result = await holidayService.fetchHolidays(year);
      holidays.assignAll(result.holidays);
      holidayFromApi.value = result.fromApi;
      holidaySourceLabel.value = result.sourceName;
    } finally {
      isLoadingHolidays.value = false;
    }
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<GroupTaskItem> tasksForDate(DateTime date) {
    return tasks
        .where((t) => t.dueDate != null && _sameDay(t.dueDate!, date))
        .toList();
  }

  List<HolidayItem> holidaysForDate(DateTime date) {
    return holidays.where((h) => _sameDay(h.date, date)).toList();
  }

  static String formatShortDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  String _formatNow() {
    final now = DateTime.now();
    return '${now.day.toString().padLeft(2, '0')}/'
        '${now.month.toString().padLeft(2, '0')}/${now.year} '
        '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}';
  }

  /// Demonstrasi Poin 04 & 05: membaca token dari FlutterSecureStorage dan
  /// mengirimkannya lewat header "Authorization: Bearer $token".
  Future<void> testProtectedRequest() async {
    isTestingApi.value = true;
    try {
>>>>>>> 29b4f5c (tambah fitur ganti tema dan welcome screen)
      final auth = Get.find<AuthController>();
      final myEmail = auth.userEmail.value.trim();
      final myName = auth.userProfile.value.fullName.trim().isNotEmpty
          ? auth.userProfile.value.fullName.trim()
          : (myEmail.isNotEmpty ? myEmail : 'Anggota Baru');

      final existingIdx = groups.indexWhere(
        (g) =>
            g.id.toUpperCase() == upperToken ||
            g.inviteCode.toUpperCase() == upperToken,
      );

      if (existingIdx != -1) {
        final target = groups[existingIdx];
        final alreadyMember = target.members.any(
          (m) =>
              (myEmail.isNotEmpty &&
                  m.email.toLowerCase() == myEmail.toLowerCase()) ||
              m.nama.toLowerCase() == myName.toLowerCase(),
        );
        if (!alreadyMember) {
          final updatedMembers = [
            ...target.members,
            GroupMember(
              id: 'm_${DateTime.now().millisecondsSinceEpoch}',
              nama: myName,
              email: myEmail,
              nim: '-',
              peran: 'Anggota Undangan',
              akses: GroupAccessRole.editor,
            ),
          ];
          groups[existingIdx] = target.copyWith(members: updatedMembers);
        }
        activeGroupId.value = target.id;
        _hydrateActiveGroupData();
        _persistGroups();
        return groups[existingIdx];
      }

      // Jika kode/link berasal dari kelompok lain (simulasi sinkronisasi lintas perangkat)
      if (upperToken.startsWith('INV-') || upperToken.startsWith('TF-')) {
        final groupId = upperToken.startsWith('TF-')
            ? upperToken
            : 'TF-${upperToken.replaceFirst('INV-', '')}';
        final inviteCode = upperToken.startsWith('INV-')
            ? upperToken
            : 'INV-${upperToken.replaceFirst('TF-', '')}';

        final joinedGroup = TaskGroup(
          id: groupId,
          nama: 'Kelompok $groupId',
          deskripsi: 'Bergabung melalui kode undangan $inviteCode.',
          inviteCode: inviteCode,
          members: [
            GroupMember(
              id: 'm_owner',
              nama: 'Admin ($groupId)',
              email: 'admin@taskflow.app',
              nim: '-',
              peran: 'Admin Kelompok',
              akses: GroupAccessRole.admin,
            ),
            GroupMember(
              id: 'm_${DateTime.now().millisecondsSinceEpoch}',
              nama: myName,
              email: myEmail,
              nim: '-',
              peran: 'Anggota',
              akses: GroupAccessRole.editor,
            ),
          ],
          rawTasks: [
            GroupTaskItem(
              id: 't_join_${DateTime.now().millisecondsSinceEpoch}',
              judul: 'Koordinasi Awal Kelompok $groupId',
              deskripsi: 'Menyamakan pembagian tugas setelah bergabung via undangan.',
              penanggungJawab: myName,
              prioritas: 'Sedang',
              tenggat: formatShortDate(DateTime.now().add(const Duration(days: 2))),
              dueDateIso: DateTime.now()
                  .add(const Duration(days: 2))
                  .toIso8601String()
                  .split('T')
                  .first,
              status: TaskStatus.todo,
            ).toJson(),
          ],
          notifications: [
            AppNotificationItem(
              id: 'n_join_${DateTime.now().millisecondsSinceEpoch}',
              title: 'Berhasil Bergabung',
              message: 'Anda bergabung ke Kelompok $groupId ($inviteCode).',
              type: AppNotificationType.reminder,
              createdAtIso: DateTime.now().toIso8601String(),
            ),
          ],
        );

        groups.insert(0, joinedGroup);
        activeGroupId.value = joinedGroup.id;
        _hydrateActiveGroupData();
        _persistGroups();
        return joinedGroup;
      }

      return null;
    }

    void addMember({
      required String nama,
      String email = '',
      String nim = '-',
      String peran = 'Anggota',
      GroupAccessRole akses = GroupAccessRole.editor,
    }) {
      final idx = groups.indexWhere((g) => g.id == activeGroupId.value);
      if (idx == -1) return;
      final member = GroupMember(
        id: 'm_${DateTime.now().millisecondsSinceEpoch}',
        nama: nama.trim(),
        email: email.trim(),
        nim: nim.trim().isEmpty ? '-' : nim.trim(),
        peran: peran.trim().isEmpty ? 'Anggota' : peran.trim(),
        akses: akses,
      );
      groups[idx] = groups[idx].copyWith(
        members: [...groups[idx].members, member],
      );
      _hydrateActiveGroupData();
      _persistGroups();
    }

    void updateMemberAccess(String memberId, GroupAccessRole newAccess) {
      final idx = groups.indexWhere((g) => g.id == activeGroupId.value);
      if (idx == -1) return;
      final updated = groups[idx]
          .members
          .map((m) => m.id == memberId ? m.copyWith(akses: newAccess) : m)
          .toList();
      groups[idx] = groups[idx].copyWith(members: updated);
      _hydrateActiveGroupData();
      _persistGroups();
    }

    void removeMember(String memberId) {
      final idx = groups.indexWhere((g) => g.id == activeGroupId.value);
      if (idx == -1 || groups[idx].members.length <= 1) return;
      final updated =
          groups[idx].members.where((m) => m.id != memberId).toList();
      groups[idx] = groups[idx].copyWith(members: updated);
      _hydrateActiveGroupData();
      _persistGroups();
    }

    // --- Filter & Ringkasan Tugas (C, D, E, I) ---

    List<GroupTaskItem> get filteredTasks {
      final query = searchQuery.value.trim().toLowerCase();
      return tasks.where((t) {
        final matchesFilter = switch (selectedFilter.value) {
          'To Do' || 'Proses' => t.status == TaskStatus.todo,
          'In Progress' => t.status == TaskStatus.inProgress,
          'Done' || 'Selesai' => t.status == TaskStatus.done,
          _ => true,
        };
        if (!matchesFilter) return false;
        if (query.isEmpty) return true;
        return t.judul.toLowerCase().contains(query) ||
            t.deskripsi.toLowerCase().contains(query) ||
            t.penanggungJawab.toLowerCase().contains(query);
      }).toList();
    }

    List<GroupTaskItem> tasksByStatus(TaskStatus status) =>
        tasks.where((t) => t.status == status).toList();

    int get todoCount => tasks.where((t) => t.status == TaskStatus.todo).length;
    int get inProgressCount =>
        tasks.where((t) => t.status == TaskStatus.inProgress).length;
    int get completedCount =>
        tasks.where((t) => t.status == TaskStatus.done).length;
    int get pendingCount => tasks.length - completedCount;
    int get proofCount => tasks.where((t) => t.adaBukti).length;

    double get completionRatio =>
        tasks.isEmpty ? 0.0 : completedCount / tasks.length;
    int get completionPercent => (completionRatio * 100).round();

    List<GroupTaskItem> get upcomingDeadlines {
      final pending = tasks.where((t) => !t.selesai).toList();
      pending.sort((a, b) {
        final da = a.dueDate;
        final db = b.dueDate;
        if (da == null && db == null) return 0;
        if (da == null) return 1;
        if (db == null) return -1;
        return da.compareTo(db);
      });
      return pending;
    }

    GroupTaskItem? findTaskById(String id) {
      for (final t in tasks) {
        if (t.id == id) return t;
      }
      return null;
    }

    List<MemberProgressReport> memberProgressReports(
      List<AnggotaKelompok> members,
    ) {
      final map = <String, MemberProgressReport>{};
      for (final m in members) {
        map[m.nama] = MemberProgressReport(
          nama: m.nama,
          peran: m.peran,
          total: 0,
          selesai: 0,
          berbukti: 0,
        );
      }

      for (final task in tasks) {
        final existing = map[task.penanggungJawab];
        final role = existing?.peran ?? 'Anggota';
        map[task.penanggungJawab] = MemberProgressReport(
          nama: task.penanggungJawab,
          peran: role,
          total: (existing?.total ?? 0) + 1,
          selesai: (existing?.selesai ?? 0) + (task.selesai ? 1 : 0),
          berbukti: (existing?.berbukti ?? 0) + (task.adaBukti ? 1 : 0),
        );
      }

      return map.values.toList();
    }

    // --- CRUD Tugas & Notifikasi Otomatis (D, E, G, H) ---

    void addTask({
      required String judul,
      required String deskripsi,
      required String penanggungJawab,
      required String prioritas,
      required String tenggat,
      DateTime? dueDate,
      TaskStatus status = TaskStatus.todo,
      String? buktiFotoBase64,
      String? buktiCatatan,
    }) {
      final hasProof =
          buktiFotoBase64 != null && buktiFotoBase64.trim().isNotEmpty;
      final dueIso = dueDate != null
          ? DateTime(dueDate.year, dueDate.month, dueDate.day)
              .toIso8601String()
              .split('T')
              .first
          : null;
      final displayDue = tenggat.trim().isNotEmpty
          ? tenggat.trim()
          : (dueDate != null ? formatShortDate(dueDate) : 'Minggu Ini');

      final item = GroupTaskItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        judul: judul.trim(),
        deskripsi: deskripsi.trim(),
        penanggungJawab: penanggungJawab,
        prioritas: prioritas,
        tenggat: displayDue,
        dueDateIso: dueIso,
        status: status,
        buktiFotoBase64: hasProof ? buktiFotoBase64 : null,
        buktiCatatan: hasProof && (buktiCatatan?.trim().isNotEmpty ?? false)
            ? buktiCatatan!.trim()
            : null,
        buktiWaktu: hasProof ? _formatNow() : null,
      );
      tasks.insert(0, item);
      _pushNotification(
        title: 'Tugas Baru Ditambahkan',
        message: '"${item.judul}" ditugaskan ke ${item.penanggungJawab}.',
        type: AppNotificationType.newTask,
        taskId: item.id,
      );
      _commitActiveGroupState();
    }

    void editTask(
      String id, {
      required String judul,
      required String deskripsi,
      required String penanggungJawab,
      required String prioritas,
      required String tenggat,
      DateTime? dueDate,
      TaskStatus? status,
    }) {
      final index = tasks.indexWhere((t) => t.id == id);
      if (index == -1) return;
      final current = tasks[index];
      final dueIso = dueDate != null
          ? DateTime(dueDate.year, dueDate.month, dueDate.day)
              .toIso8601String()
              .split('T')
              .first
          : current.dueDateIso;

      tasks[index] = current.copyWith(
        judul: judul.trim(),
        deskripsi: deskripsi.trim(),
        penanggungJawab: penanggungJawab,
        prioritas: prioritas,
        tenggat: tenggat.trim().isEmpty ? current.tenggat : tenggat.trim(),
        dueDateIso: dueIso,
        status: status ?? current.status,
      );
      _commitActiveGroupState();
    }

    void updateTaskStatus(String id, TaskStatus newStatus) {
      final index = tasks.indexWhere((t) => t.id == id);
      if (index == -1) return;
      final current = tasks[index];
      if (current.status == newStatus) return;
      tasks[index] = current.copyWith(status: newStatus);
      _pushNotification(
        title: 'Status Tugas Diperbarui',
        message: '"${current.judul}" pindah ke ${newStatus.label}.',
        type: AppNotificationType.statusChange,
        taskId: current.id,
      );
      _commitActiveGroupState();
    }

    void toggleTaskStatus(String id) {
      final index = tasks.indexWhere((t) => t.id == id);
      if (index == -1) return;
      final current = tasks[index];
      final nextStatus =
          current.selesai ? TaskStatus.todo : TaskStatus.done;
      updateTaskStatus(id, nextStatus);
    }

    void attachProof(
      String id, {
      required String base64Image,
      String? catatan,
    }) {
      final index = tasks.indexWhere((t) => t.id == id);
      if (index == -1) return;
      final current = tasks[index];
      final cleanNote = catatan?.trim();
      tasks[index] = current.copyWith(
        buktiFotoBase64: base64Image,
        buktiCatatan: (cleanNote != null && cleanNote.isNotEmpty)
            ? cleanNote
            : 'Foto bukti pengerjaan',
        buktiWaktu: _formatNow(),
      );
      _commitActiveGroupState();
    }

    void attachProofLocation(
      String id, {
      required double latitude,
      required double longitude,
      required String alamat,
    }) {
      final index = tasks.indexWhere((t) => t.id == id);
      if (index == -1) return;
      tasks[index] = tasks[index].copyWith(
        buktiLatitude: latitude,
        buktiLongitude: longitude,
        buktiAlamat: alamat,
      );
      _commitActiveGroupState();
    }

    void removeProof(String id) {
      final index = tasks.indexWhere((t) => t.id == id);
      if (index == -1) return;
      tasks[index] =
          tasks[index].copyWith(clearProof: true, clearLocation: true);
      _commitActiveGroupState();
    }

    void deleteTask(String id) {
      tasks.removeWhere((t) => t.id == id);
      _commitActiveGroupState();
    }

    // --- Notifikasi (G) ---

    int get unreadNotificationCount =>
        notifications.where((n) => !n.isRead).length;

    void _pushNotification({
      required String title,
      required String message,
      required AppNotificationType type,
      String? taskId,
    }) {
      notifications.insert(
        0,
        AppNotificationItem(
          id: 'n_${DateTime.now().microsecondsSinceEpoch}',
          title: title,
          message: message,
          type: type,
          createdAtIso: DateTime.now().toIso8601String(),
          taskId: taskId,
        ),
      );
      if (notifications.length > 30) {
        notifications.removeRange(30, notifications.length);
      }
    }

    void markNotificationRead(String id) {
      final idx = notifications.indexWhere((n) => n.id == id);
      if (idx == -1) return;
      notifications[idx] = notifications[idx].copyWith(isRead: true);
      _commitActiveGroupState();
    }

    void markAllNotificationsRead() {
      notifications.assignAll(
        notifications.map((n) => n.copyWith(isRead: true)).toList(),
      );
      _commitActiveGroupState();
    }

    void refreshDeadlineReminders() {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final urgent = tasks.where((t) {
        if (t.selesai || t.dueDate == null) return false;
        final diff = t.dueDate!.difference(today).inDays;
        return diff <= 2;
      }).toList();

      if (urgent.isNotEmpty) {
        _pushNotification(
          title: 'Pengingat Deadline (${urgent.length} tugas)',
          message: urgent
              .take(3)
              .map((t) => '${t.judul} (${t.tenggat})')
              .join(', '),
          type: AppNotificationType.deadline,
          taskId: urgent.first.id,
        );
      } else if (pendingCount > 0) {
        _pushNotification(
          title: 'Pengingat Tugas Belum Selesai',
          message: 'Terdapat $pendingCount tugas kelompok yang masih perlu diselesaikan.',
          type: AppNotificationType.reminder,
        );
      }
      _commitActiveGroupState();
    }

    // --- Kalender & Hari Libur REST API (F) ---

    Future<void> loadHolidays(int year) async {
      isLoadingHolidays.value = true;
      try {
        final result = await holidayService.fetchHolidays(year);
        holidays.assignAll(result.holidays);
        holidayFromApi.value = result.fromApi;
        holidaySourceLabel.value = result.sourceName;
      } finally {
        isLoadingHolidays.value = false;
      }
    }

    bool _sameDay(DateTime a, DateTime b) =>
        a.year == b.year && a.month == b.month && a.day == b.day;

    List<GroupTaskItem> tasksForDate(DateTime date) {
      return tasks
          .where((t) => t.dueDate != null && _sameDay(t.dueDate!, date))
          .toList();
    }

    List<HolidayItem> holidaysForDate(DateTime date) {
      return holidays.where((h) => _sameDay(h.date, date)).toList();
    }

    static String formatShortDate(DateTime dt) {
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des',
      ];
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
    }

    String _formatNow() {
      final now = DateTime.now();
      return '${now.day.toString().padLeft(2, '0')}/'
          '${now.month.toString().padLeft(2, '0')}/${now.year} '
          '${now.hour.toString().padLeft(2, '0')}:'
          '${now.minute.toString().padLeft(2, '0')}';
    }

    /// Demonstrasi Poin 04 & 05: membaca token dari FlutterSecureStorage dan
    /// mengirimkannya lewat header "Authorization: Bearer $token".
    Future<void> testProtectedRequest() async {
      isTestingApi.value = true;
      try {
        final auth = Get.find<AuthController>();
        final token =
            await auth.storage.read(key: AppConstants.secureTokenKey) ??
                auth.token.value;

        if (token.isEmpty) {
          apiTestResult.value = {
            'error': 'Token tidak ditemukan di FlutterSecureStorage',
          };
          return;
        }

        final response = await auth.authService.fetchProtectedEndpoint(
          token,
          apiKey: auth.apiKey.value,
        );
        apiTestResult.value = response;
      } catch (e) {
        apiTestResult.value = {
          'error': e.toString(),
        };
      } finally {
        isTestingApi.value = false;
      }
    }
  }
