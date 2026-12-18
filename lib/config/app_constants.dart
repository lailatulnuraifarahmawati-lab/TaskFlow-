/// Model data untuk anggota kelompok pada aplikasi manajemen tugas kelompok.
class AnggotaKelompok {
  final String nama;
  final String nim;
  final String peran;

  const AnggotaKelompok({
    required this.nama,
    required this.nim,
    required this.peran,
  });

  Map<String, dynamic> toJson() => {
        'nama': nama,
        'nim': nim,
        'peran': peran,
      };

  factory AnggotaKelompok.fromJson(Map<String, dynamic> json) {
    return AnggotaKelompok(
      nama: json['nama']?.toString() ?? '',
      nim: json['nim']?.toString() ?? '',
      peran: json['peran']?.toString() ?? 'Anggota',
    );
  }
}

/// Konstanta aplikasi TUDOO.
class AppConstants {
  AppConstants._();

  static const String appTitle = 'TUDOO — Manajemen Tugas Kelompok';
  static const String shortTitle = 'TUDOO';
  static const String appTagline = 'Kolaborasi Tugas & Ruang Kerja Kelompok';

  // Akun demo resmi reqres.in
  static const String demoEmail = 'eve.holt@reqres.in';
  static const String demoPassword = 'cityslicka';
  static const String baseApiUrl = 'https://reqres.in/api';

  // Kunci penyimpanan
  static const String secureTokenKey = 'token';
  static const String secureEmailKey = 'user_email';
  static const String secureApiKey = 'reqres_api_key';
  static const String prefDarkModeKey = 'is_dark_mode';
  static const String prefGroupMembersKey = 'group_members';
  static const String prefTasksKey = 'group_tasks';
  static const String prefSeenWelcomeKey = 'has_seen_welcome';

  /// Daftar default anggota tim.
  static const List<AnggotaKelompok> defaultAnggotaKelompok = [
    AnggotaKelompok(
      nama: 'Ketua Tim',
      nim: 'TD-01',
      peran: 'Project Lead',
    ),
    AnggotaKelompok(
      nama: 'Anggota Tim 1',
      nim: 'TD-02',
      peran: 'UI/UX & Frontend',
    ),
    AnggotaKelompok(
      nama: 'Anggota Tim 2',
      nim: 'TD-03',
      peran: 'Backend & API',
    ),
    AnggotaKelompok(
      nama: 'Anggota Tim 3',
      nim: 'TD-04',
      peran: 'QA & Dokumentasi',
    ),
  ];
}

