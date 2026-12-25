# Bukti pengujian Mobile 13

Pengujian HTTP langsung terhadap Laravel Modul 11 dengan database uji.

| Uji | Langkah | HTTP | Target |
|---|---|---:|---:|
| 1 | Registrasi Budi | 201 | 201 |
| 2 | Registrasi email yang sama | 409 | 409 |
| 3 | Login dengan password salah | 401 | 401 |
| 4 | Login Budi | 200 | 200 |
| 5 | Tambah tanpa lampiran | 201 | 201 |
| 6 | Tambah dengan gambar | 201 | 201 |
| 8 | Ubah artikel dan ganti gambar | 200 | 200 |
| 9 | Buka gambar | 200 | 200 |
| 9 | Hapus gambar | 200 | 200 |
| 9 | Buka gambar yang sudah dihapus | 404 | 404 |
| 10 | Hapus artikel milik Budi | 200 | 200 |
| 11 | Registrasi akun pembanding Andi | 201 | 201 |
| 11 | Login Andi | 200 | 200 |
| 11 | Andi membuka detail artikel Budi | 200 | 200 |
| 11 | Andi mencoba menghapus artikel Budi | 403 | 403 |
| Bersih | Budi menghapus artikel uji kedua | 200 | 200 |
| 13 | Logout Budi | 200 | 200 |
| 13 | Token Budi setelah logout | 401 | 401 |
| Bersih | Logout Andi | 200 | 200 |

## Bukti emulator
- [01-beranda](screenshots/01-beranda.png)
- [02-cache-offline](screenshots/02-cache-offline.png)
- [03-kembali-online](screenshots/03-kembali-online.png)
- [04-tema-gelap](screenshots/04-tema-gelap.png)

Respons HTTP pada tabel membuktikan perilaku backend. Bukti UI untuk pengujian 1–10 tersedia di [laporan langkah 34–35](BAGIAN_E_UJI_34_35.md). Bukti UI untuk pengujian 11–14 masih belum lengkap.
