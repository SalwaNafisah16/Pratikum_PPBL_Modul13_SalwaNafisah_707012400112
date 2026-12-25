# E. Materi Praktikum — Mobile 13
Salwa Nafisah — 707012400112

Proyek Blog Post menggunakan REST API Laravel Modul 11 dan SQLite lokal pada Flutter.

## 1. Memeriksa Instalasi Flutter
```powershell
flutter doctor
```

## 2. Menjalankan Server Laravel Modul 11
```powershell
php artisan serve --host=0.0.0.0 --port=8000
```

## 3. Mengetahui Alamat IP Laptop
```powershell
ipconfig
```

## 4. Membuat Proyek Flutter
```powershell
flutter create mobile13
```

## 5. Menambahkan Package
```powershell
flutter pub get
```

## 6. Mengizinkan Akses Internet di Android
Kode: `android/app/src/main/AndroidManifest.xml`.

## 7. Membuat Struktur Folder

## 8. Mengatur Alamat API
Emulator menggunakan http://10.0.2.2:8000/api. Untuk HP, gunakan IPv4 laptop melalui opsi --dart-define=API_HOST.
Kode: `lib/config/api_config.dart`.

## 9. Membuat Warna dan Tema Aplikasi
Kode: `lib/config/app_theme.dart`.

## 10. Membuat Model User
Kode: `lib/models/user.dart`.

## 11. Membuat Fungsi Bantuan
Kode: `lib/utils/helpers.dart`.

## 12. Membuat Model Post
Kode: `lib/models/post.dart`.

## 13. Membuat Model UploadFile
Kode: `lib/models/upload_file.dart`.

## 14. Membuat Kelas LocalDb
Kode: `lib/services/local_db.dart`.

## 15. Menulis Kelas ApiService
Kode: `lib/services/api_service.dart`.

## 16. Memahami Isi ApiService

## 17. Membuat AuthState
Kode: `lib/cubits/auth_state.dart`.

## 18. Membuat AuthCubit
Kode: `lib/cubits/auth_cubit.dart`.

## 19. Membuat PostState
Kode: `lib/cubits/post_state.dart`.

## 20. Membuat PostCubit
Kode: `lib/cubits/post_cubit.dart`.

## 21. Membuat ThemeCubit
Kode: `lib/cubits/theme_cubit.dart`.

## 22. Membuat ConnectivityCubit
Kode: `lib/cubits/connectivity_cubit.dart`.

## 23. Membuat GradientButton dan AppTextField
Kode: `lib/widgets/gradient_button.dart`, `lib/widgets/app_text_field.dart`.

## 24. Membuat AuthLayout dan InfoView
Kode: `lib/widgets/auth_layout.dart`, `lib/widgets/info_view.dart`.

## 25. Membuat HomeHeader, PostCard, dan AttachmentTile
Kode: `lib/widgets/home_header.dart`, `lib/widgets/post_card.dart`, `lib/widgets/attachment_tile.dart`.

## 26. Membuat SyncStatusBar
Kode: `lib/widgets/sync_status_bar.dart`.

## 27. Membuat Halaman Login
Kode: `lib/pages/login_page.dart`.

## 28. Membuat Halaman Registrasi
Kode: `lib/pages/register_page.dart`.

## 29. Membuat Halaman Utama
Kode: `lib/pages/home_page.dart`.

## 30. Membuat Halaman Detail Artikel
Kode: `lib/pages/post_detail_page.dart`.

## 31. Membuat Halaman Form Artikel
Kode: `lib/pages/post_form_page.dart`.

## 32. Menulis main.dart
Kode: `lib/main.dart`.

## 33. Menjalankan Aplikasi
```powershell
flutter run
```

## 34. Menguji Registrasi dan Login
Skenario modul: daftar, email duplikat, password salah, login.

## 35. Menguji Tambah, Ubah, dan Hapus Artikel
Skenario modul: tambah, ubah, hapus, unggah dan buka lampiran, serta batas 5 MB.

## 36. Menguji Hak Akses dan Sesi Login
Skenario modul: otorisasi pemilik, pemulihan sesi, logout, dan server mati.

## 37. Menguji Mode Offline, Sinkronisasi, dan Tema
Skenario modul: cache daftar dan detail, sinkronisasi otomatis, dan tema.

## Hasil aktual
API Laravel /api/posts merespons HTTP 200. Backend memakai database SQLite uji terpisah pada sesi ini. Pengecekan API mencakup registrasi, login, pembuatan artikel contoh, dan pemuatan daftar.
APK x64 berhasil dibangun dan dibuka di emulator. Artikel dari API tampil pada beranda, lalu tetap tampil setelah aplikasi dibuka ulang dalam mode pesawat. Skenario lainnya pada langkah 34–37 belum seluruhnya diverifikasi di emulator.

## Bukti emulator

- [01-beranda](screenshots/01-beranda.png)
- [02-cache-offline](screenshots/02-cache-offline.png)
- [03-kembali-online](screenshots/03-kembali-online.png)
