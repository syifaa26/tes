# Q-Fuel

Proyek Flutter Android untuk pencarian SPBU dan catatan BBM pribadi. Tiga menu tanpa akun: SPBU, Catatan BBM, Kendaraan. SQLite menyimpan kendaraan, pengisian dan favorit. Tersedia filter/ringkasan BBM, pencarian SPBU, jarak garis lurus saat diminta dan navigasi eksternal. Katalog awal berisi dua lokasi Balikpapan, diperiksa dari sumber daring; belum survei lapangan dan belum mencakup seluruh SPBU kota.

Dokumentasi dibuat ulang pada 2026-11-23 dari percakapan, backlog dan kondisi proyek. Isi bukan pemulihan identik setiap berkas lama.

## Status pengembangan

Kebijakan Privasi untuk Hadri Harazit (hadri@pemasukan.me) siap dihosting: [HTML](privacy-site/dist/index.html), [ZIP hosting](dist/qfuel-privacy-policy.zip), [panduan](privacy-site/README.md). Kontak source aplikasi sudah diperbarui; APK/AAB dan ZIP review di bawah masih snapshot sebelum kontak baru. [Verifikasi kebijakan](docs/phase6/PRIVACY_PUBLICATION.md). URL hosting belum diberikan.

[Paket review APK/AAB](dist/qfuel-review-1.0.0+1-20261123-142416.zip) tersedia dengan checksum, panduan dan lembar uji perangkat. [Hasil pengemasan](docs/phase6/HANDOFF_AUDIT.md). Paket belum dipublikasikan; logo sumber belum memenuhi ukuran ikon listing dan uji HP belum dilakukan.

Pembaruan QF-14: Kebijakan Privasi offline dan pengecualian backup Android tersedia; analyzer 0 issues/65 tes lulus. APK/AAB terbaru berhasil dibangun; signature, XML backup dan alignment ZIP/ELF 16 KB lulus. [Audit terbaru](docs/phase6/AUDIT.md), [draf privasi](docs/phase6/PRIVACY_POLICY.md), [bahan Console](docs/phase6/PLAY_CONSOLE.md) dan [listing](docs/phase6/STORE_LISTING.md). Kontak/URL publik, akun dan uji HP belum lengkap. Catatan fase 5 berikut adalah checkpoint sebelum QF-14.

Pekerjaan terbaru: APK dan AAB release source sampai QF-12 sudah dibangun ulang; analyzer bersih, 64 tes lulus, signature dan validasi AAB lulus. Bukti terbaru: [audit release](docs/release-current/AUDIT.md). QF-13/REL-06 masih menunggu pengujian HP; publikasi Google Play belum dilakukan. Fitur: [audit fase 5](docs/phase5/AUDIT.md), [format cadangan](docs/phase5/BACKUP_FORMAT.md) dan [sumber katalog](docs/phase4/DATA_SOURCES.md).

- [PRD](prd.md)
- [Backlog dan progres](BACKLOG.md)
- [Pedoman implementasi](GEMINI.md)
- [Temuan dan batas verifikasi](revision.md)
- [Tindak lanjut](perbaikan.md)
- [Bukti checkpoint](docs/RELEASE_CHECKLIST.md)
- [Sumber aset](docs/ASSET_SOURCES.md)
- [Konten dan usia](docs/CONTENT_AGE.md)
- [Skenario dan status pengujian perangkat](docs/DEVICE_TEST.md)

## Pengembangan

Minimum Dart >=3.9.2 <4.0.0. SDK lokal yang ditemukan: Flutter 3.35.5/Dart 3.9.2. Path Flutter, Android SDK dan Java harus sesuai mesin; local.properties bukan bukti mode suatu APK yang sudah dihasilkan.

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --release
flutter build appbundle --release
```

Build ulang AAB release berhasil pada 2026-11-23, exit 0, setelah perbaikan toolchain lokal. Analyzer dan dua tes juga sudah lulus; bukti terbaru tersedia pada laporan checkpoint. Lisensi di docs/licenses merupakan aset runtime yang dirujuk pubspec.yaml dan lib/main.dart; jangan hapus folder tersebut.

## Signing dan artefak

Artefak terkini 2026-11-23: APK 50.808.880 byte dan AAB 42.392.072 byte, memuat pembaruan QF-14. Hash, sertifikat, manifest dan aturan backup ada di [audit terbaru](docs/phase6/AUDIT.md). Catatan ukuran/build di bawah adalah riwayat checkpoint sebelumnya.

Keystore lokal: android/.secrets/qfuel-upload.jks. Konfigurasi/alias/password: android/key.properties. Cadangkan keduanya secara privat, jangan commit atau lampirkan pada tugas. Jangan mengganti key aplikasi yang sudah dipublikasikan.

- APK: build/app/outputs/flutter-apk/app-release.apk.
- AAB: build/app/outputs/bundle/release/app-release.aab.

Pada 2026-11-23, APK sekitar 45,94 MiB dan AAB sekitar 39,14 MiB ditemukan serta signature-nya diperiksa. AAB sudah dibangun ulang dan lulus pemeriksaan Flutter. Instalasi perangkat dan kelulusan Play Store masih belum dilakukan.



APK/AAB yang tersedia dibuat sebelum transisi fase 1. Build debug source fase 1 sudah berhasil pada terminal pengguna. APK/AAB release lama tetap belum mencakup perubahan fase 1.


Untuk menuntaskan build native fase 1, lihat [panduan build Android](docs/phase1/BUILD_ANDROID.md). Mode offline paksa lokal telah diperbaiki dan build terminal pengguna sudah berhasil; penolakan Maven terdahulu adalah riwayat.



APK debug terbaru memuat Catatan BBM fase 3: build/app/outputs/flutter-apk/app-debug.apk. Build exit 0; analyzer 0 issues dan 29 tes lulus. Bukti: [audit fase 3](docs/phase3/AUDIT.md). Uji HP dan build release terbaru masih terpisah.

APK debug terbaru memuat fitur sampai QF-12: build/app/outputs/flutter-apk/app-debug.apk. Analyzer 0 issues, 64 tes lulus, build debug/signature/permission diperiksa. Catatan fase 1–4 di atas adalah riwayat. Bukti: [audit fase 5](docs/phase5/AUDIT.md). Uji HP dan build release terbaru masih tertunda.
