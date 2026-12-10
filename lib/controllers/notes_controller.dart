import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../config/app_constants.dart';
import '../controllers/auth_controller.dart';

/// Model tugas & catatan kelompok pada Aplikasi Manajemen Tugas Kelompok.
class GroupTaskItem {
  final String id;
  final String judul;
  final String deskripsi;
  final String penanggungJawab;
  final String prioritas;
  final String tenggat;
  final bool selesai;

  const GroupTaskItem({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.penanggungJawab,
    required this.prioritas,
    required this.tenggat,
    this.selesai = false,
  });

  GroupTaskItem copyWith({
    String? judul,
    String? deskripsi,
    String? penanggungJawab,
    String? prioritas,
    String? tenggat,
    bool? selesai,
  }) {
    return GroupTaskItem(
      id: id,
      judul: judul ?? this.judul,
      deskripsi: deskripsi ?? this.deskripsi,
      penanggungJawab: penanggungJawab ?? this.penanggungJawab,
      prioritas: prioritas ?? this.prioritas,
      tenggat: tenggat ?? this.tenggat,
      selesai: selesai ?? this.selesai,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'judul': judul,
        'deskripsi': deskripsi,
        'penanggungJawab': penanggungJawab,
        'prioritas': prioritas,
        'tenggat': tenggat,
        'selesai': selesai,
      };

  factory GroupTaskItem.fromJson(Map<String, dynamic> json) {
    return GroupTaskItem(
      id: json['id']?.toString() ?? '',
      judul: json['judul']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString() ?? '',
      penanggungJawab: json['penanggungJawab']?.toString() ?? 'Tim Kelompok',
      prioritas: json['prioritas']?.toString() ?? 'Sedang',
      tenggat: json['tenggat']?.toString() ?? 'Minggu Ini',
      selesai: json['selesai'] == true,
    );
  }
}

/// Controller untuk mengelola daftar tugas & catatan kelompok serta uji Bearer API.
class NotesController extends GetxController {
  final GetStorage prefs = GetStorage();

  final tasks = <GroupTaskItem>[].obs;
  final selectedFilter = 'Semua'.obs; // Semua | Proses | Selesai
  final isTestingApi = false.obs;
  final apiTestResult = Rxn<Map<String, dynamic>>();

  @override
  void onInit() {
    super.onInit();
    _loadTasks();
  }

  void _loadTasks() {
    final stored = prefs.read<List<dynamic>>(AppConstants.prefTasksKey);
    if (stored != null && stored.isNotEmpty) {
      tasks.assignAll(
        stored
            .whereType<Map>()
            .map((e) => GroupTaskItem.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
      return;
    }

    final members = Get.find<AuthController>().anggotaKelompok;
    String memberAt(int index) =>
        index < members.length ? members[index].nama : 'Anggota Kelompok';

    tasks.assignAll([
      GroupTaskItem(
        id: 't1',
        judul: 'Implementasi Form Login & Validasi',
        deskripsi:
            'Membuat Form + GlobalKey<FormState> untuk validasi email & password (min 6 karakter).',
        penanggungJawab: memberAt(1),
        prioritas: 'Tinggi',
        tenggat: 'Pertemuan 11',
        selesai: true,
      ),
      GroupTaskItem(
        id: 't2',
        judul: 'Integrasi POST Login ke reqres.in',
        deskripsi:
            'Mengirim kredensial ke REST API dan menerima token autentikasi.',
        penanggungJawab: memberAt(2),
        prioritas: 'Tinggi',
        tenggat: 'Pertemuan 11',
        selesai: true,
      ),
      GroupTaskItem(
        id: 't3',
        judul: 'Simpan Token di FlutterSecureStorage',
        deskripsi:
            'Mengamankan token login secara terenkripsi agar tidak tersimpan plain text.',
        penanggungJawab: memberAt(0),
        prioritas: 'Tinggi',
        tenggat: 'Besok',
        selesai: false,
      ),
      GroupTaskItem(
        id: 't4',
        judul: 'Proteksi Halaman dengan AuthMiddleware',
        deskripsi:
            'Mencegah akses langsung ke /catatan tanpa status login aktif.',
        penanggungJawab: memberAt(3),
        prioritas: 'Sedang',
        tenggat: 'Akhir Pekan',
        selesai: false,
      ),
    ]);
  }

  List<GroupTaskItem> get filteredTasks {
    switch (selectedFilter.value) {
      case 'Proses':
        return tasks.where((t) => !t.selesai).toList();
      case 'Selesai':
        return tasks.where((t) => t.selesai).toList();
      default:
        return tasks;
    }
  }

  int get completedCount => tasks.where((t) => t.selesai).length;

  void addTask({
    required String judul,
    required String deskripsi,
    required String penanggungJawab,
    required String prioritas,
    required String tenggat,
  }) {
    final item = GroupTaskItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      judul: judul.trim(),
      deskripsi: deskripsi.trim(),
      penanggungJawab: penanggungJawab,
      prioritas: prioritas,
      tenggat: tenggat.trim().isEmpty ? 'Minggu Ini' : tenggat.trim(),
    );
    tasks.insert(0, item);
    _persistTasks();
  }

  void toggleTaskStatus(String id) {
    final index = tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;
    final current = tasks[index];
    tasks[index] = current.copyWith(selesai: !current.selesai);
    _persistTasks();
  }

  void deleteTask(String id) {
    tasks.removeWhere((t) => t.id == id);
    _persistTasks();
  }

  void _persistTasks() {
    prefs.write(
      AppConstants.prefTasksKey,
      tasks.map((e) => e.toJson()).toList(),
    );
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

