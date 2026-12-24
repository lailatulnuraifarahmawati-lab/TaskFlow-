**PROPOSAL PROYEK AKHIR
TASKFLOW — APLIKASI MANAJEMEN TUGAS KELOMPOK BERBASIS MOBILE**

**Anggota Kelompok :**
1.	Lailatul Nur Aifa Rahmawati (4124007)
2.	Siti Masito (4124011)
3.	Asykaril Kafifulloh (4124048)


**1. Latar Belakang**
	
	Dalam kegiatan perkuliahan, mahasiswa sering mendapatkan tugas kelompok yang membutuhkan pembagian pekerjaan, koordinasi antaranggota, serta pengaturan tenggat waktu. Pengelolaan tugas yang hanya mengandalkan pesan grup dapat menyebabkan informasi tidak teratur, pembagian tanggung jawab kurang jelas, dan keterlambatan penyelesaian pekerjaan.
	Berdasarkan permasalahan tersebut, kami mengusulkan aplikasi TaskFlow, yaitu aplikasi mobile untuk membantu mahasiswa mengelola tugas kelompok secara terstruktur. TaskFlow dirancang agar dapat digunakan oleh banyak kelompok mahasiswa dalam satu aplikasi. Setiap pengguna dapat membuat akun pribadi, membuat kelompok sendiri, atau bergabung dengan kelompok lain melalui kode maupun link undangan. Setiap kelompok memiliki ruang kerja dan data tugas masing-masing sehingga tidak tercampur dengan kelompok lainnya.
  
**2. Tujuan**

1. Mempermudah mahasiswa dalam mengelola tugas kelompok.
2. Memudahkan pembagian tugas dan tanggung jawab kepada anggota.
3. Memantau status dan perkembangan pengerjaan tugas.
4. Menyediakan pengingat terhadap tenggat waktu.
5. Memungkinkan pengguna membuat dan bergabung dengan beberapa kelompok.
6. Menghubungkan seluruh anggota kelompok melalui sinkronisasi data secara realtime.
7. Menyediakan penyimpanan data lokal dan cloud.


**3. Fitur Utama Aplikasi**

A. Autentikasi Pengguna

•	Register akun menggunakan email dan password.

•	Login dan logout.

•	Pengelolaan profil pengguna.

B. Manajemen Kelompok

•	Membuat kelompok baru.

•	Menghasilkan Group ID secara otomatis.

•	Menghasilkan kode atau link undangan kelompok.

•	Mengundang anggota melalui WhatsApp atau media lainnya.

•	Bergabung dengan kelompok menggunakan kode atau link undangan.

•	Mengelola anggota dan hak akses kelompok.

•	Berpindah dari satu kelompok ke kelompok lainnya.

C. Dashboard

•	Menampilkan jumlah seluruh tugas.

•	Menampilkan tugas belum dikerjakan.

•	Menampilkan tugas sedang dikerjakan.

•	Menampilkan tugas selesai.

•	Menampilkan deadline terdekat.

•	Menampilkan ringkasan progres kelompok.

D. Manajemen Tugas

•	Menambah tugas.

•	Mengedit dan menghapus tugas.

•	Menentukan prioritas tugas.

•	Menentukan tenggat waktu.

•	Menentukan anggota yang bertanggung jawab.

•	Menambahkan deskripsi tugas.

E. Kanban Board

•	To Do: tugas belum dikerjakan.

•	In Progress: tugas sedang dikerjakan.

•	Done: tugas telah selesai.

•	Memperbarui status pengerjaan tugas.

F. Kalender dan Deadline

•	Menampilkan jadwal tugas.

•	Melihat deadline berdasarkan tanggal.

•	Integrasi REST API untuk memperoleh informasi hari libur.

G. Notifikasi

•	Pengingat deadline.

•	Informasi tugas baru.

•	Pemberitahuan perubahan status tugas.

•	Pengingat tugas yang belum selesai.

H. Bukti Pengerjaan

•	Mengambil foto menggunakan kamera perangkat.

•	Melampirkan foto sebagai bukti pengerjaan tugas.

•	Menampilkan bukti pada detail tugas.

I. Laporan Progres

•	Menampilkan jumlah tugas selesai dan belum selesai.

•	Menampilkan persentase penyelesaian tugas kelompok.

•	Memantau progres setiap anggota.


**4. Sistem Kerja dan Sinkronisasi Kelompok**
	TaskFlow menggunakan sistem akun pribadi dan Group ID untuk membedakan setiap kelompok.
Alur penggunaannya:
1.	Pengguna melakukan registrasi dan login.
2.	Pengguna dapat membuat kelompok baru atau bergabung dengan kelompok yang sudah ada.
3.	Jika membuat kelompok, sistem menghasilkan Group ID dan link undangan secara otomatis.
4.	Admin membagikan link undangan kepada anggota lainnya.
5.	Anggota membuka link, login atau registrasi, kemudian mengonfirmasi keanggotaan.
6.	Setelah bergabung, seluruh anggota dapat mengakses data kelompok sesuai hak aksesnya.
7.	Setiap perubahan data tugas akan disinkronkan melalui Cloud Firestore sehingga anggota dapat melihat pembaruan secara realtime.
	Setiap kelompok memiliki data anggota, tugas, kalender, dan laporan masing-masing. Dengan demikian, data antar kelompok tidak tercampur dan aksesnya dibatasi berdasarkan keanggotaan.

**5. Teknologi yang Digunakan**

Teknologi	Kegunaan
Flutter dan Dart	Pengembangan aplikasi mobile
GetX	State management dan navigasi
Firebase Authentication	Registrasi dan login
Cloud Firestore	Penyimpanan cloud dan sinkronisasi realtime
SQLite	Penyimpanan data lokal
REST API	Integrasi informasi hari libur
Camera / Image Picker	Pengambilan foto bukti tugas
Firebase Storage	Penyimpanan foto bukti pengerjaan
Local Notifications	Pengingat deadline

**6. Pembagian Tugas Anggota**

**Laila**

•	Merancang UI/UX aplikasi.

•	Membuat Dashboard.

•	Mengatur navigasi dan GetX.

•	Mengintegrasikan seluruh fitur aplikasi.

•	Membuat Login dan Register.

•	Mengintegrasikan Firebase Authentication.

**Siti masito**

•	Membuat profil pengguna.

•	Mengembangkan fitur pembuatan kelompok dan keanggotaan.

•	Membuat manajemen tugas.

•	Mengembangkan Kanban Board.

•	Mengintegrasikan SQLite.

•	Memuat fitur kamera dan bukti pengerjaan.

**Aril**

•	Mengembangkan kalender dan deadline.

•	Mengintegrasikan REST API.

•	Membuat notifikasi.

•	Mengintegrasikan Cloud Firestore dan sinkronisasi data.

•	Membantu pengembangan laporan progres.

	Seluruh anggota ikut melakukan integrasi, pengujian, dan perbaikan aplikasi.
	
  
**7. Hasil yang Diharapkan**

	Aplikasi TaskFlow diharapkan dapat menjadi solusi pengelolaan tugas kelompok mahasiswa yang mudah digunakan, terstruktur, dan terintegrasi. Aplikasi ini tidak hanya digunakan oleh satu kelompok, tetapi dapat digunakan oleh berbagai kelompok mahasiswa dalam satu sistem. Setiap kelompok dapat membuat ruang kerja sendiri, mengundang anggota melalui link, membagikan tugas, dan memantau progres secara realtime.
  
**8. Penutup**

	Demikian proposal proyek akhir TaskFlow ini disusun sebagai rancangan pengembangan aplikasi Mobile Programming. Kami berharap aplikasi ini dapat memenuhi kompetensi praktikum serta memberikan manfaat dalam membantu mahasiswa mengelola tugas kelompok secara lebih efektif, terorganisasi, dan kolaboratif.

