// Dihasilkan dari privacy-site/policy.json oleh privacy-site/build.mjs.
abstract final class PrivacyPolicy {
  static const updatedOn = '23 November 2026';
  static const developerName = 'Hadri Harazit';
  static const supportEmail = 'hadri@pemasukan.me';
  static const sections = <({String title, String body})>[
    (
      title: 'Data yang Anda simpan',
      body:
          'Q-Fuel dapat digunakan tanpa membuat akun. Aplikasi menyimpan plat, '
          'tipe dan nama kendaraan; tanggal pengisian, odometer, liter, biaya, '
          'jenis BBM, nama SPBU dan catatan; serta favorit SPBU di database lokal '
          'perangkat.\n\nData tersebut digunakan untuk mengelola kendaraan, '
          'menampilkan riwayat, menerapkan filter dan menghitung ringkasan '
          'pengisian. Q-Fuel tidak mengunggah data tersebut secara otomatis ke '
          'server pengembang dan tidak menjual data pengguna. Anda tidak perlu '
          'memberikan nomor rekening atau informasi kartu pembayaran untuk '
          'mencatat biaya BBM.',
    ),
    (
      title: 'Lokasi atas permintaan',
      body:
          'Hanya saat Anda memilih SPBU Terdekat, Q-Fuel meminta izin lokasi '
          'Android dan membaca satu posisi untuk menghitung jarak garis lurus ke '
          'SPBU dalam katalog. Lokasi perkiraan dapat digunakan. Posisi diproses '
          'sementara di memori, tidak disimpan di database atau cadangan, dan '
          'tidak dikirim ke server pengembang.\n\nTidak ada pelacakan lokasi latar '
          'belakang. Anda dapat menolak atau mencabut izin melalui pengaturan '
          'Android. Pencarian SPBU dan pencatatan BBM tetap tersedia tanpa izin '
          'lokasi. Layanan lokasi Android dapat melakukan pemrosesannya sendiri '
          'sesuai pengaturan dan kebijakannya.',
    ),
    (
      title: 'Aplikasi peta dan papan klip',
      body:
          'Saat Anda memilih Navigasi, Q-Fuel membuka aplikasi peta atau browser '
          'dengan koordinat tujuan SPBU dan, pada tautan geo, nama SPBU. Q-Fuel '
          'tidak menyertakan posisi Anda, plat atau catatan pengisian dalam tautan '
          'tersebut. Aplikasi peta atau browser dapat memproses data menurut '
          'kebijakannya sendiri.\n\nSaat Anda memilih aksi salin, informasi SPBU '
          'atau katalog publik ditempatkan di papan klip perangkat.',
    ),
    (
      title: 'Cadangan yang Anda pilih',
      body:
          'Ekspor menyimpan kendaraan, catatan BBM dan favorit sebagai berkas JSON '
          'melalui pemilih berkas sistem. Berkas tidak memuat posisi pengguna atau '
          'isi katalog SPBU. JSON tidak dienkripsi oleh Q-Fuel. Provider yang Anda '
          'pilih, termasuk penyimpanan cloud, dapat menerima, menyimpan atau '
          'mengirim berkas sesuai ketentuan dan kebijakannya. Simpan cadangan di '
          'tempat yang Anda percaya dan batasi aksesnya.\n\nImpor membaca berkas '
          'yang Anda pilih dan mengganti seluruh data pribadi hanya setelah '
          'pratinjau dan konfirmasi. Q-Fuel tidak mengunggah cadangan ke server '
          'pengembang.\n\nQ-Fuel menonaktifkan Android Auto Backup dan mengecualikan '
          'data aplikasi dari backup cloud serta transfer perangkat yang mengikuti '
          'aturan Android. Alat migrasi produsen dapat berperilaku berbeda. '
          'Pengaturan ini tidak menghapus salinan lama yang dibuat versi aplikasi '
          'sebelumnya atau layanan lain. Gunakan ekspor dan impor manual untuk '
          'memindahkan data.',
    ),
    (
      title: 'Keamanan dan layanan lain',
      body:
          'Database berada di penyimpanan privat aplikasi. Q-Fuel tidak '
          'menambahkan enkripsi database sendiri. Lindungi perangkat dengan kunci '
          'layar dan lindungi berkas cadangan Anda.\n\nAplikasi tidak menggunakan '
          'iklan, analitik pelacakan atau sinkronisasi ke server pengembang. '
          'Layanan lokasi perangkat, aplikasi peta dan provider berkas dapat '
          'menjalankan pemrosesannya sendiri. Tidak ada metode penyimpanan atau '
          'pengiriman data yang dapat dijamin sepenuhnya bebas risiko.',
    ),
    (
      title: 'Penyimpanan dan penghapusan',
      body:
          'Data lokal dipertahankan sampai Anda mengubah atau menghapusnya. Buka '
          'Informasi aplikasi, pilih Cadangan dan data pribadi, lalu Hapus Semua '
          'Data Pribadi untuk menghapus kendaraan, catatan BBM dan favorit setelah '
          'konfirmasi. Katalog SPBU tetap tersedia.\n\nMenghapus penyimpanan '
          'aplikasi atau mencopot aplikasi melalui Android juga menghapus database '
          'lokal. Cadangan eksternal dan salinan lama di layanan lain harus Anda '
          'hapus secara terpisah. Penghapusan baris aplikasi bukan jaminan '
          'penghapusan forensik media penyimpanan. Karena database berada di '
          'perangkat Anda, pengembang tidak dapat mengakses atau menghapus '
          'database tersebut dari jarak jauh.',
    ),
    (
      title: 'Pesan kepada pengembang',
      body:
          'Jika Anda menghubungi hadri@pemasukan.me, pengembang menerima alamat '
          'email, isi pesan dan lampiran yang Anda kirim secara sukarela. '
          'Informasi tersebut digunakan untuk menjawab pertanyaan, menangani '
          'permintaan privasi atau membantu menyelesaikan masalah yang Anda '
          'laporkan, bukan untuk iklan.\n\nKorespondensi diproses melalui layanan '
          'email yang digunakan pengirim dan penerima. Pesan disimpan selama '
          'diperlukan untuk menangani keperluan tersebut dan memenuhi kewajiban '
          'yang berlaku. Anda dapat menghubungi email yang sama untuk meminta '
          'penghapusan korespondensi, sepanjang penyimpanannya tidak lagi '
          'diperlukan. Pengiriman email tidak memberikan pengembang akses otomatis '
          'ke database lokal Anda.',
    ),
    (
      title: 'Cakupan dan perubahan',
      body:
          'Q-Fuel membantu pemilik kendaraan dan komuter mencatat BBM pribadi. '
          'Aplikasi tidak dirancang khusus untuk anak-anak dan tidak meminta '
          'tanggal lahir atau membuat profil usia pengguna.\n\nKatalog awal memuat '
          'dua lokasi Balikpapan dari sumber daring berlisensi ODbL, belum survei '
          'lapangan atau mencakup seluruh kota. Q-Fuel tidak berafiliasi dengan '
          'operator SPBU dan tidak menyediakan stok, antrean atau kondisi '
          'operasional langsung.\n\nKebijakan ini akan diperbarui jika cara aplikasi '
          'menangani data berubah. Tanggal pembaruan dicantumkan pada kebijakan. '
          'Jika suatu perubahan memerlukan izin atau persetujuan tambahan, '
          'aplikasi akan memintanya sesuai kebutuhan sebelum pemrosesan tersebut '
          'dilakukan.',
    ),
    (
      title: 'Kontak',
      body:
          'Pengembang dan pengelola Q-Fuel: Hadri Harazit.\n\nPertanyaan dukungan, '
          'privasi atau permintaan terkait data dapat disampaikan ke '
          'hadri@pemasukan.me.',
    ),
  ];
}
