import 'guide_models.dart';

/// Panduan mahasantri, dari melihat nilai sampai mengunduh rapor.
const List<GuideChapter> mahasantriGuideChapters = [
  GuideChapter(
    id: 'mahasantri-masuk',
    title: 'Masuk & Mengenal Dashboard Pribadi',
    goal: 'Memahami cara masuk dan membaca ringkasan perkembangan pribadi.',
    steps: [
      'Buka aplikasi, lalu pilih "Masuk".',
      'Isi email dan kata sandi akun mahasantri.',
      'Di Beranda, Anda melihat ringkasan penilaian dan nilai pribadi.',
      'Gunakan tab Beranda, Perkembangan, Riwayat, dan Profil.',
    ],
    tip:
        'Jika akun Anda belum terhubung ke data mahasantri, hubungi admin '
        'agar tautan akun dilengkapi.',
    target: GuideTarget.homeTab,
  ),
  GuideChapter(
    id: 'mahasantri-riwayat',
    title: 'Melihat Riwayat Nilai',
    goal: 'Menemukan dan membaca daftar penilaian yang pernah Anda terima.',
    steps: [
      'Buka tab "Riwayat".',
      'Gunakan pencarian atau filter kategori dan periode bila perlu.',
      'Daftar penilaian akan menampilkan tanggal, kategori, juz, dan predikat.',
      'Tekan salah satu kartu untuk membuka detail.',
    ],
    tip:
        'Anda hanya dapat melihat penilaian milik sendiri. Data mahasantri '
        'lain tidak ditampilkan.',
    target: GuideTarget.historyTab,
  ),
  GuideChapter(
    id: 'mahasantri-detail',
    title: 'Membaca Detail Penilaian',
    goal:
        'Memahami isi satu penilaian, termasuk juz, predikat, nilai, dan '
        'catatan musyrifah.',
    steps: [
      'Buka tab "Riwayat", lalu pilih satu penilaian.',
      'Periksa tanggal, kategori, dan rentang juz.',
      'Baca predikat dan nilai numerik bila tersedia.',
      'Baca catatan atau evaluasi dari musyrifah.',
    ],
    tip:
        'Jika ada data yang terasa salah, hubungi musyrifah atau admin. '
        'Perubahan hanya dapat dilakukan oleh petugas.',
    target: GuideTarget.historyTab,
  ),
  GuideChapter(
    id: 'mahasantri-perkembangan',
    title: 'Melihat Grafik Perkembangan',
    goal: 'Melihat tren nilai dan distribusi predikat dari waktu ke waktu.',
    steps: [
      'Buka tab "Perkembangan".',
      'Lihat grafik tren penilaian per bulan.',
      'Lihat distribusi predikat untuk mengetahui capaian yang dominan.',
      'Gunakan informasi ini untuk mengetahui bagian yang perlu ditingkatkan.',
    ],
    tip:
        'Grafik dihitung dari penilaian yang memiliki nilai. Jika belum ada '
        'nilai, grafik akan tampil kosong.',
    target: GuideTarget.progressTab,
  ),
  GuideChapter(
    id: 'mahasantri-rapor',
    title: 'Mengunduh Rapor PDF',
    goal: 'Membuat dan menyimpan rapor pribadi dalam bentuk PDF.',
    steps: [
      'Dari Beranda, pilih "Rapor PDF".',
      'Pilih "Rapor Individu".',
      'Tekan tombol unduh.',
      'Simpan atau bagikan file PDF yang dihasilkan.',
    ],
    tip:
        'Rapor hanya memuat data milik Anda. Rapor ditandatangani musyrifah '
        "penilai dan Direktur Rumah Qur'an Salima.",
    target: GuideTarget.report,
  ),
  GuideChapter(
    id: 'mahasantri-profil',
    title: 'Mengubah Nama & Telepon',
    goal: 'Memperbarui nama atau nomor telepon pada profil akun sendiri.',
    steps: [
      'Buka tab "Profil".',
      'Tekan ikon edit di bagian atas.',
      'Ubah nama atau nomor telepon.',
      'Simpan perubahan.',
    ],
    tip:
        'Role dan status akun tidak dapat diubah sendiri. Hubungi admin jika '
        'ada perubahan data akun.',
    target: GuideTarget.profileTab,
  ),
  GuideChapter(
    id: 'mahasantri-keluar',
    title: 'Keluar dari Akun',
    goal:
        'Keluar dari akun dengan aman, terutama saat memakai perangkat '
        'bersama.',
    steps: [
      'Buka tab "Profil".',
      'Gulir ke bawah, lalu tekan "Keluar dari Akun".',
      'Tekan "Keluar" pada dialog konfirmasi.',
    ],
    tip:
        'Selalu keluar setelah memakai perangkat bersama agar data pribadi '
        'tetap aman.',
    target: GuideTarget.profileTab,
  ),
];
