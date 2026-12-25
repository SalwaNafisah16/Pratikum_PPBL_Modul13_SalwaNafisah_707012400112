# l. Menguji Aplikasi — Mobile13 Blog Post

Screenshot diambil langsung dari aplikasi Android. Respons backend tersedia di [BUKTI_UJI.md](BUKTI_UJI.md).

## 34. Menguji Registrasi dan Login

### Pengujian 1

Registrasi akun baru. Form diisi dari aplikasi dan muncul pesan “Registrasi berhasil, silakan login”.

![uji01-form-registrasi](screenshots/uji01-form-registrasi.png)

![uji01-hasil-registrasi](screenshots/uji01-hasil-registrasi.png)

### Pengujian 2

Email duplikat. Aplikasi menampilkan pesan penolakan ketika email yang sama dipakai lagi.

![uji02-email-duplikat](screenshots/uji02-email-duplikat.png)

### Pengujian 3

Password salah. Aplikasi menampilkan pesan gagal login.

![uji03-password-salah](screenshots/uji03-password-salah.png)

### Pengujian 4

Login berhasil. Beranda menampilkan sapaan untuk Budi Emulator.

![uji04-login-berhasil](screenshots/uji04-login-berhasil.png)

## 35. Menguji Tambah, Ubah, dan Hapus Artikel

### Pengujian 5

Artikel tanpa lampiran. Bukti mencakup form dan artikel yang terbit.

![uji05-artikel-terbit](screenshots/uji05-artikel-terbit.png)

![uji05-form-artikel](screenshots/uji05-form-artikel.png)

### Pengujian 6

Artikel dengan gambar. Bukti mencakup pratinjau dan lampiran pada detail artikel.

![uji06-hasil-gambar](screenshots/uji06-hasil-gambar.png)

![uji06-pratinjau-gambar](screenshots/uji06-pratinjau-gambar.png)

### Pengujian 7

File melebihi 5 MB. File ZIP uji berukuran 6 MiB ditolak dengan pesan “Ukuran file maksimal 5 MB”.

![uji07-file-di-atas-5mb](screenshots/uji07-file-di-atas-5mb.png)

### Pengujian 8

Ubah artikel. Lampiran lama diganti dari form, lalu perubahan disimpan.

![uji08-form-ubah](screenshots/uji08-form-ubah.png)

![uji08-ganti-lampiran](screenshots/uji08-ganti-lampiran.png)

![uji08-hasil-ubah](screenshots/uji08-hasil-ubah.png)

### Pengujian 9

Lampiran. Bukti memperlihatkan aksi membuka lampiran, penghapusan dari form, dan hasil setelah disimpan.

![uji09-buka-lampiran](screenshots/uji09-buka-lampiran.png)

![uji09-hapus-lampiran](screenshots/uji09-hapus-lampiran.png)

![uji09-hasil-hapus-lampiran](screenshots/uji09-hasil-hapus-lampiran.png)

### Pengujian 10

Hapus artikel. Bukti mencakup dialog konfirmasi dan hasil penghapusan pada beranda.

![uji10-hasil-hapus-artikel](screenshots/uji10-hasil-hapus-artikel.png)

![uji10-konfirmasi-hapus](screenshots/uji10-konfirmasi-hapus.png)
