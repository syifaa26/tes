# Kebijakan Privasi Q-Fuel — berkas hosting

Pengembang: Hadri Harazit. Kontak: hadri@pemasukan.me.

Unggah **dist/index.html** ke hosting statis Anda. Satu berkas ini sudah berisi teks dan CSS; tidak memerlukan Node, database, JavaScript, font, gambar atau layanan eksternal pada server hosting.

Contoh penempatan: unggah sebagai index.html di folder privacy agar URL halaman berakhir /privacy/. Sesuaikan dengan panel hosting. Alamat hosting belum ditentukan dan tidak ditebak dari domain email.

Setelah diunggah, buka URL publik lewat jendela privat tanpa login. Pastikan HTTPS berfungsi, seluruh isi dan kontak terbaca, URL tidak dibatasi wilayah/password, serta tautan email dan daftar isi berfungsi. Masukkan URL sebenarnya ke Play Console. Berkas lokal ini belum merupakan bukti hosting atau persetujuan Google Play.

Sumber tunggal isi kebijakan ada di policy.json. Untuk menghasilkan ulang HTML, dokumen proyek dan isi privasi aplikasi, jalankan dari root proyek:

```text
node privacy-site/build.mjs
```

Perubahan Dart hasil generator perlu diformat dan diuji sebelum build aplikasi baru. APK/AAB dan ZIP review yang sudah dibuat sebelumnya tetap snapshot lama sampai dibangun ulang. Hosting halaman HTML tidak otomatis memperbarui aplikasi yang terpasang.
