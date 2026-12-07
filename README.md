# TaskFlow-
kelompok 6
PROPOSAL PROYEK AKHIR
Aplikasi Manajemen Tugas Kelompok: TaskFlow

Mata Kuliah:Mobile Programming  
**Dosen Pengampu:Pak Miftah 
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
  
### 4. Pembagian Tugas Anggota
Setiap anggota bertanggung jawab penuh atas pengembangan, pengujian, dan presentasi modul masing-masing:

1. **Laila — UI/UX, Routing & Autentikasi (Target: Pertemuan 10–11)**
   * Melakukan inisialisasi proyek Flutter dan konfigurasi navigasi menggunakan GetX.
   * Membangun fitur Registrasi, Login, dan Manajemen Sesi pengguna.
   * Mendesain antarmuka (*UI/UX*) untuk halaman Dashboard, Form Tugas, dan Profil.

2. **Sito — Database Lokal (SQLite) & Fitur Device (Target: Pertemuan 12–13)**
   * Mengintegrasikan fitur **Kamera** (`image_picker`) untuk pengambilan foto bukti penyelesaian tugas.
   * Membangun dan mengelola database lokal **SQLite** (`sqflite`) untuk penyimpanan data secara *offline* (CRUD lokal).

3. **Aril — Cloud Database, REST API & Testing (Target: Pertemuan 14–15)**
   * Mengintegrasikan **Firebase / Supabase** untuk sinkronisasi data tugas antar anggota secara *real-time*.
   * Mengintegrasikan **REST API** untuk pengecekan informasi hari libur nasional pada tanggal *deadline* tugas.
   * Melakukan pengujian aplikasi (*testing*), membangun file `.apk`, serta menyusun dokumentasi akhir di GitHub.


## Jadwal Pengerjaan (Milestone)
* Pertemuan 10: Finalisasi proposal, struktur folder, dan wireframe navigasi di GitHub.

* Pertemuan 11: Implementasi modul Login & Register berfungsi.

* Pertemuan 12: Integrasi fitur Kamera pada halaman penyelesaian tugas.

* Pertemuan 13: Implementasi penyimpanan lokal CRUD menggunakan SQLite.

* Pertemuan 14: Sinkronisasi data ke Cloud Database & integrasi REST API.

* Pertemuan 15: Pengujian aplikasi, perbaikan bug, dan pembuatan file .apk.

* UAS: Presentasi kelompok dan demo aplikasi langsung.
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


