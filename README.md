# TaskFlow-
kelompok 6
PROPOSAL PROYEK AKHIR
Aplikasi Manajemen Tugas Kelompok: TaskFlow

Mata Kuliah:Mobile Programming  
**Dosen Pengampu:Pak Mif  
**Program Studi:Sistem Informasi — Fakultas Saintek, Unipdu Jombang  

---

1. Identitas Kelompok
Kelompok:5
Tema Pilihan:Tema 3 — TaskFlow (Manajemen Tugas Kelompok)
Teknologi Utama:** Flutter (Dart), GetX, SQLite, Firebase/Supabase, REST API
Anggota Kelompok:**
  1. Laila
  2. Sito
  3. Aril

---

2. Deskripsi Aplikasi
TaskFlow adalah aplikasi mobile berbasis Flutter untuk membantu tim mahasiswa atau kelompok kerja mengelola pembagian tugas secara terstruktur dan real-time. Pengguna dapat membuat daftar tugas, menetapkan anggota penanggung jawab, memantau status progres (*To Do*, *In Progress*, *Done*), serta melampirkan bukti penyelesaian tugas menggunakan kamera perangkat. Aplikasi dirancang dengan pendekatan *offline-first* menggunakan SQLite dan tersinkronisasi ke *cloud* sehingga tetap dapat diakses saat koneksi internet tidak stabil.

---

3. Struktur Aplikasi & Alur Navigasi (Routing GetX)
Aplikasi dibangun dengan pola arsitektur modular berbasis **GetX** dengan alur halaman sebagai berikut:

1. **Splash Screen (`/splash`)**
   * Pengecekan status sesi login pengguna.
2. **Modul Autentikasi (`/login` & `/register`)**
   * Registrasi akun baru dan login menggunakan Email & Password.
3. **Halaman Utama / Dashboard (`/home`)**
   * Ringkasan statistik tugas (*Pending*, *Proses*, *Selesai*).
   * Daftar tugas kelompok dengan filter berdasarkan status dan penanggung jawab.
   * Indikator peringatan *deadline* (terintegrasi dengan REST API Kalender Hari Libur).
4. **Form Tambah / Edit Tugas (`/task-form`)**
   * Input judul tugas, deskripsi, *deadline*, prioritas, dan pemilihan anggota yang ditugaskan.
5. **Detail & Penyelesaian Tugas (`/task-detail`)**
   * Perubahan status progres tugas.
   * Fitur **Kamera / Galeri** untuk mengunggah foto bukti penyelesaian tugas.
6. **Profil & Sinkronisasi (`/profile`)**
   * Informasi akun pengguna, status sinkronisasi data lokal (SQLite) ke *Cloud*, dan tombol *Logout*.

#### Struktur Direktori Source Code (`lib/`)
```text
lib/
├── app/
│   ├── data/
│   │   ├── models/          # Model data (TaskModel, UserModel)
│   │   ├── providers/       # Koneksi REST API & Helper SQLite
│   │   └── services/        # Layanan Autentikasi & Cloud Database
│   ├── modules/
│   │   ├── auth/            # Tampilan & Controller Login/Register
│   │   ├── home/            # Tampilan & Controller Dashboard Tugas
│   │   ├── task_detail/     # Tampilan & Controller Detail & Kamera
│   │   └── profile/         # Tampilan & Controller Profil Pengguna
│   ├── routes/              # Manajemen rute halaman (GetPage)
│   └── utils/               # Konfigurasi tema warna & konstanta
└── main.dart                # Entry point aplikasi
