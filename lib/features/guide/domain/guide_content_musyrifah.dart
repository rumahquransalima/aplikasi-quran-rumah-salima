import 'guide_models.dart';

/// Panduan musyrifah, dari input penilaian sampai rapor cabang.
const List<GuideChapter> musyrifahGuideChapters = [
  GuideChapter(
    id: 'musyrifah-masuk',
    title: 'Masuk & Mengenal Dashboard Cabang',
    goal:
        'Memahami cara masuk dan membaca ringkasan cabang tempat Anda '
        'bertugas.',
    steps: [
      'Buka aplikasi, lalu pilih "Masuk".',
      'Isi email dan kata sandi akun musyrifah.',
      'Di Beranda, Anda melihat ringkasan mahasantri dan penilaian cabang '
      'tugas Anda. Angka di lingkar adalah rata-rata nilai bulan ini.',
      'Gunakan tab Beranda, Perkembangan, Riwayat, dan Profil.',
    ],
    tip:
        'Jika cabang Anda belum muncul, hubungi admin untuk penugasan '
        'musyrifah.',
    target: GuideTarget.homeTab,
  ),
  GuideChapter(
    id: 'musyrifah-ziyadah',
    title: 'Input Ziyadah & Murojaah',
    goal: 'Mengisi penilaian setoran hafalan baru dan pengulangan hafalan.',
    steps: [
      'Dari Beranda, pilih "Input Penilaian".',
      'Pilih kategori "Ziyadah" atau "Murojaah".',
      'Pilih mahasantri dan tanggal penilaian.',
      'Isi juz dari dan juz sampai dengan format 1a–10b.',
      'Pilih predikat: Mumtaz, Jayyid Jiddan, Jayyid, atau Mengulang.',
      'Nilai numerik terisi otomatis dari predikat dan rubrik. Sesuaikan bila '
      'perlu; nilai wajib diisi sebelum menyimpan.',
      'Tambahkan catatan bila perlu, lalu simpan.',
    ],
    tip:
        'Identitas penilai diisi otomatis. Anda hanya perlu memilih '
        'mahasantri dan mengisi hasil penilaian.',
    target: GuideTarget.assessmentFormZiyadah,
  ),
  GuideChapter(
    id: 'musyrifah-tahsin',
    title: 'Input Tahsin & Tashih',
    goal: 'Mengisi penilaian perbaikan bacaan dan verifikasi bacaan.',
    steps: [
      'Dari Beranda, pilih "Input Penilaian".',
      'Pilih kategori "Tahsin" atau "Tashih".',
      'Pilih mahasantri dan tanggal penilaian.',
      'Isi juz dari dan juz sampai.',
      'Tulis evaluasi pada kolom paragraf yang tersedia.',
      'Pilih predikat, lalu sesuaikan nilai numerik yang terisi otomatis.',
      'Simpan. Nilai numerik wajib diisi.',
    ],
    tip:
        'Kolom evaluasi dipakai untuk menjelaskan bagian bacaan yang perlu '
        'diperbaiki atau dipertahankan.',
    target: GuideTarget.assessmentFormTahsin,
  ),
  GuideChapter(
    id: 'musyrifah-tasmi',
    title: "Input Tasmi' & Juziah",
    goal: 'Mengisi penilaian simaan hafalan dan penilaian per juz.',
    steps: [
      'Dari Beranda, pilih "Input Penilaian".',
      "Pilih kategori \"Tasmi'\" atau \"Juziah\".",
      'Pilih mahasantri dan tanggal penilaian.',
      'Isi juz, pilih predikat bila perlu, lalu isi nilai numerik sesuai '
      'rubrik yang berlaku.',
      'Tambahkan catatan bila ada, lalu simpan.',
    ],
    tip:
        'Gunakan rubrik penilaian sebagai panduan memilih predikat dan '
        'rentang nilai.',
    target: GuideTarget.assessmentFormTasmi,
  ),
  GuideChapter(
    id: 'musyrifah-riwayat',
    title: 'Melihat Riwayat & Mencari Data',
    goal: 'Menemukan penilaian mahasantri di cabang Anda dengan cepat.',
    steps: [
      'Buka tab "Riwayat".',
      'Ketik nama atau NIS mahasantri pada kolom pencarian.',
      'Gunakan filter kategori dan periode.',
      'Kartu bertanda "Diperbarui" berarti penilaian pernah dikoreksi.',
      'Tekan kartu penilaian untuk melihat detail.',
    ],
    tip:
        'Riwayat hanya menampilkan data dari cabang yang ditugaskan kepada '
        'Anda.',
    target: GuideTarget.historyTab,
  ),
  GuideChapter(
    id: 'musyrifah-koreksi',
    title: 'Mengoreksi Penilaian',
    goal: 'Memperbaiki penilaian yang salah dengan alasan yang tercatat.',
    steps: [
      'Buka Riwayat, lalu pilih penilaian yang ingin dikoreksi.',
      'Tekan "Koreksi".',
      'Ubah field yang salah.',
      'Isi alasan koreksi. Alasan wajib diisi.',
      'Simpan. Perubahan tercatat di audit log.',
    ],
    tip:
        'Mahasantri melihat nilai terbaru dan tanggal pembaruan, tetapi tidak '
        'melihat alasan atau identitas pengoreksi. Musyrifah dapat mengoreksi, '
        'tetapi tidak dapat menghapus penilaian; penghapusan hanya dilakukan '
        'admin.',
    target: GuideTarget.historyTab,
  ),
  GuideChapter(
    id: 'musyrifah-perkembangan',
    title: 'Melihat Perkembangan & Ranking Cabang',
    goal: 'Membaca tren dan peringkat mahasantri di cabang tugas Anda.',
    steps: [
      'Buka tab "Perkembangan".',
      'Gunakan chip filter untuk memilih periode, cabang tugas, atau kategori.',
      'Lihat "Perlu Perhatian" untuk menemukan mahasantri yang menurun, bernilai '
      'rendah, belum dinilai, atau lama tidak dinilai.',
      'Lihat grafik "Tren Nilai Rata-rata" dan "Rincian Kategori" untuk '
      'mengetahui capaian per kategori.',
      'Buka ranking untuk melihat peringkat mahasantri cabang Anda.',
    ],
    tip:
        'Data yang tampil mengikuti hak akses cabang Anda. Cabang lain tidak '
        'akan terlihat.',
    target: GuideTarget.progressTab,
  ),
  GuideChapter(
    id: 'musyrifah-rapor',
    title: 'Membuat Rapor Individu & Laporan Cabang',
    goal:
        'Mengunduh rapor mahasantri atau laporan gabungan cabang dalam '
        'bentuk PDF.',
    steps: [
      'Dari Beranda, pilih "Rapor & Laporan PDF".',
      'Pilih "Rapor Individu" atau "Laporan Gabungan".',
      'Pilih mahasantri atau cabang Anda.',
      'Tekan tombol unduh, lalu simpan atau bagikan PDF.',
    ],
    tip:
        'Rapor memuat tanda tangan musyrifah penilai dan Direktur Rumah '
        "Qur'an Salima.",
    target: GuideTarget.report,
  ),
  GuideChapter(
    id: 'musyrifah-profil',
    title: 'Mengubah Profil & Keluar',
    goal: 'Memperbarui nama atau telepon dan keluar dari akun dengan aman.',
    steps: [
      'Buka tab "Profil".',
      'Tekan ikon edit untuk mengubah nama atau nomor telepon.',
      'Simpan perubahan.',
      'Untuk keluar, tekan "Keluar dari Akun", lalu konfirmasi.',
    ],
    tip:
        'Role dan status akun tidak dapat diubah sendiri. Hubungi admin jika '
        'ada perubahan akses.',
    target: GuideTarget.profileTab,
  ),
];
