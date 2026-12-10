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

/// Konstanta aplikasi dan materi Pertemuan 11 (Authentication & Security).
class AppConstants {
  AppConstants._();

  static const String appTitle =
      'APLIKASI MANAJEMEN TUGAS KELOMPOK BERBASIS MOBILE';
  static const String shortTitle = 'Manajemen Tugas Kelompok';
  static const String courseBadge = 'Mobile Programming · Pertemuan 11';
  static const String topicTitle = '1. Authentication & Security';
  static const String institutionInfo =
      'Program Studi Sistem Informasi · Fakultas Saintek · Unipdu Jombang';
  static const String caseStudyInfo =
      'Melanjutkan Studi Kasus "Aplikasi Catatan" — Daftar tugas & catatan kelompok kini dilindungi Login, Secure Storage, dan Route Middleware GetX.';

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

  /// Daftar default Anggota Kelompok (dapat diubah langsung melalui UI atau di sini).
  static const List<AnggotaKelompok> defaultAnggotaKelompok = [
    AnggotaKelompok(
      nama: 'Anggota Kelompok 1 (Ketua)',
      nim: '4122001',
      peran: 'Project Lead & Auth',
    ),
    AnggotaKelompok(
      nama: 'Anggota Kelompok 2',
      nim: '4122002',
      peran: 'UI/UX & Form Login/Register',
    ),
    AnggotaKelompok(
      nama: 'Anggota Kelompok 3',
      nim: '4122003',
      peran: 'REST API & Secure Storage',
    ),
    AnggotaKelompok(
      nama: 'Anggota Kelompok 4',
      nim: '4122004',
      peran: 'GetX Middleware & Manajemen Tugas',
    ),
  ];

  static const List<String> capaianPembelajaran = [
    'Mahasiswa mampu menjelaskan alur autentikasi mobile (login, register, session).',
    'Mahasiswa mampu membuat form Login & Register dengan validasi.',
    'Mahasiswa mampu mengautentikasi pengguna ke REST API dan menerima token.',
    'Mahasiswa mampu menjelaskan konsep JWT (JSON Web Token).',
    'Mahasiswa mampu menyimpan token secara aman dengan Secure Storage.',
    'Mahasiswa mampu melindungi halaman tertentu dengan Route Middleware GetX.',
  ];

  static const List<String> rangkumanPertemuan = [
    'Alur startup aplikasi: cek token tersimpan -> arahkan ke Login atau langsung ke halaman utama.',
    'Login/Register memakai POST request biasa, tapi respons servernya berupa token.',
    'JWT = token berisi header, payload, dan signature — dikirim lewat header Authorization: Bearer.',
    'Token adalah data sensitif — simpan dengan flutter_secure_storage (terenkripsi), bukan GetStorage biasa.',
    'AuthController (GetX) memusatkan logic login/logout; Route Middleware melindungi halaman yang butuh login.',
  ];
}

