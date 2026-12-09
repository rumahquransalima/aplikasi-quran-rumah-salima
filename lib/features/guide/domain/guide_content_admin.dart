import 'guide_models.dart';

/// Panduan admin, disusun dari setup awal sampai operasional harian.
const List<GuideChapter> adminGuideChapters = [
  GuideChapter(
    id: 'admin-masuk',
    title: 'Masuk & Mengenal Dashboard',
    goal: 'Memahami cara masuk dan membaca ringkasan empat cabang di Beranda.',
    steps: [
      'Buka aplikasi, lalu pilih "Masuk".',
      'Isi email dan kata sandi akun admin, lalu tekan "Masuk".',
      'Di Beranda, Anda melihat ringkasan jumlah mahasantri, penilaian, dan '
      'rata-rata nilai. Angka di lingkar adalah rata-rata nilai bulan ini.',
      'Gunakan tab bawah: Beranda, Perkembangan, Riwayat, dan Profil.',
    ],
    tip:
        'Akun admin pertama dibuat lewat SQL Editor. Pendaftaran dari aplikasi '
        'selalu menghasilkan role mahasantri.',
    target: GuideTarget.homeTab,
  ),
  GuideChapter(
    id: 'admin-cabang',
    title: 'Membuat Cabang',
    goal: 'Menambahkan cabang baru dan mengelola status aktifnya.',
    steps: [
      'Buka Profil, lalu pilih "Manajemen Data & Audit Log".',
      'Pilih menu "Cabang".',
      'Tekan tombol tambah, lalu isi nama cabang.',
      'Simpan. Cabang baru langsung muncul di filter dan form penilaian.',
      'Untuk menonaktifkan, ubah status cabang alih-alih menghapusnya.',
    ],
    tip:
        'Menonaktifkan cabang lebih aman daripada menghapus karena riwayat '
        'penilaian lama tetap utuh.',
    target: GuideTarget.adminBranches,
  ),
  GuideChapter(
    id: 'admin-mahasantri',
    title: 'Menambah Mahasantri',
    goal: 'Mendaftarkan data mahasantri beserta NIS dan cabangnya.',
    steps: [
      'Buka Manajemen Data, lalu pilih "Mahasantri".',
      'Tekan tombol tambah.',
      'Isi nama lengkap, NIS, dan pilih cabang.',
      'Simpan data mahasantri.',
      'Ulangi untuk seluruh mahasantri di cabang yang Anda kelola.',
    ],
    tip: 'NIS harus unik dalam satu cabang. NIS boleh dikosongkan.',
    target: GuideTarget.adminStudents,
  ),
  GuideChapter(
    id: 'admin-tautkan-akun',
    title: 'Menautkan Akun Mahasantri',
    goal:
        'Menghubungkan akun login mahasantri dengan baris data mahasantri '
        'agar mereka bisa melihat nilai pribadi.',
    steps: [
      'Pastikan mahasantri sudah mendaftar akun dari layar Welcome.',
      'Buka Manajemen Data, lalu pilih "Mahasantri".',
      'Ketuk baris mahasantri yang akan ditautkan.',
      'Pada field "Akun mahasantri (opsional)", pilih akun yang sesuai.',
      'Tekan "Simpan".',
    ],
    tip:
        'Satu akun hanya boleh terhubung ke satu data mahasantri. Jika akun '
        'salah, lepaskan tautan terlebih dahulu.',
    target: GuideTarget.adminStudents,
  ),
  GuideChapter(
    id: 'admin-musyrifah',
    title: 'Menugaskan Musyrifah',
    goal: 'Mengubah role akun menjadi musyrifah dan menugaskannya ke cabang.',
    steps: [
      'Buka Manajemen Data, lalu pilih "Pengguna & Peran".',
      'Cari akun musyrifah, ubah role menjadi "Musyrifah", lalu simpan.',
      'Buka menu "Penugasan Musyrifah".',
      'Pilih musyrifah dan cabang tugasnya.',
      'Simpan. Satu musyrifah boleh ditugaskan ke lebih dari satu cabang.',
    ],
    tip:
        'Tanpa penugasan cabang, musyrifah tidak dapat melihat data mahasantri.',
    target: GuideTarget.adminAssignments,
  ),
  GuideChapter(
    id: 'admin-periode',
    title: 'Mengatur Periode Akademik',
    goal:
        'Membuat periode penilaian dan menentukan periode default untuk '
        'filter awal.',
    steps: [
      'Buka Manajemen Data, lalu pilih "Periode Akademik".',
      'Tekan tombol tambah.',
      'Isi nama periode, tipe, tanggal mulai, dan tanggal selesai.',
      'Simpan periode.',
      'Tandai satu periode sebagai default.',
    ],
    tip:
        'Periode default langsung dipakai sebagai filter awal di tab Riwayat '
        'dan Perkembangan.',
    target: GuideTarget.adminPeriods,
  ),
  GuideChapter(
    id: 'admin-rubrik',
    title: 'Mengatur Rubrik Penilaian',
    goal: 'Mengatur deskripsi dan rentang nilai tiap kategori serta predikat.',
    steps: [
      'Buka Manajemen Data, lalu pilih "Rubrik Penilaian".',
      'Pilih kategori dan predikat yang ingin diubah.',
      'Isi deskripsi, nilai minimum, dan nilai maksimum.',
      'Simpan. Rubrik akan tampil sebagai panduan di form penilaian.',
    ],
    tip:
        'Perubahan rubrik tidak mengubah nilai historis. Rubrik hanya '
        'panduan saat mengisi penilaian baru.',
    target: GuideTarget.adminRubrics,
  ),
  GuideChapter(
    id: 'admin-input',
    title: 'Input Penilaian',
    goal: 'Mengisi penilaian baru untuk mahasantri pada kategori yang sesuai.',
    steps: [
      'Dari Beranda, pilih "Input Penilaian".',
      'Pilih kategori: Ziyadah, Murojaah, Tahsin, Tashih, Tasmi\', atau Juziah.',
      'Pilih mahasantri dan tanggal penilaian.',
      'Isi juz dari dan juz sampai dengan format 1a–10b.',
      'Pilih predikat. Nilai numerik terisi otomatis dari predikat dan rubrik. '
      'Untuk Tasmi\' dan Juziah, predikat boleh dikosongkan.',
      'Sesuaikan nilai numerik bila perlu; nilai wajib diisi sebelum menyimpan.',
      'Tambahkan catatan bila perlu, lalu simpan.',
    ],
    tip:
        'Identitas penilai diisi otomatis dari akun yang login. Tombol simpan '
        'terkunci saat proses untuk mencegah submit ganda.',
    target: GuideTarget.assessmentFormZiyadah,
  ),
  GuideChapter(
    id: 'admin-riwayat',
    title: 'Melihat Riwayat & Mencari Data',
    goal:
        'Menemukan penilaian dengan pencarian dan filter, lalu membaca '
        'detailnya.',
    steps: [
      'Buka tab "Riwayat".',
      'Ketik nama atau NIS mahasantri pada kolom pencarian.',
      'Gunakan filter kategori, cabang, dan periode.',
      'Kartu bertanda "Diperbarui" berarti penilaian pernah dikoreksi.',
      'Tekan kartu penilaian untuk membuka detail.',
    ],
    tip:
        'Pencarian dan filter dijalankan di server, sehingga hasil tetap '
        'akurat meskipun data sudah banyak.',
    target: GuideTarget.historyTab,
  ),
  GuideChapter(
    id: 'admin-koreksi',
    title: 'Mengoreksi & Menghapus Penilaian',
    goal:
        'Memperbaiki data yang salah dengan jejak audit yang tetap tersimpan.',
    steps: [
      'Buka Riwayat, lalu pilih penilaian yang ingin dikoreksi.',
      'Tekan "Koreksi".',
      'Ubah field yang salah.',
      'Isi alasan koreksi. Alasan wajib diisi.',
      'Simpan. Perubahan tercatat di audit log.',
      'Untuk menghapus, gunakan aksi "Hapus" dan isi alasan penghapusan.',
    ],
    tip:
        'Hanya admin yang boleh menghapus. Data lama tetap tersimpan di audit '
        'log meskipun penilaian dihapus. Mahasantri melihat tanggal pembaruan '
        'untuk koreksi, tetapi tidak menerima pemberitahuan saat penilaian '
        'dihapus; hubungi mahasantri bila perlu.',
    target: GuideTarget.historyTab,
  ),
  GuideChapter(
    id: 'admin-perkembangan',
    title: 'Melihat Perkembangan & Ranking',
    goal:
        'Membaca tren, distribusi predikat, ranking, dan perbandingan periode.',
    steps: [
      'Buka tab "Perkembangan".',
      'Gunakan chip filter untuk memilih cabang, periode, atau kategori.',
      'Lihat perbandingan cabang beserta cakupan mahasantri yang sudah dinilai.',
      'Lihat grafik "Tren Nilai Rata-rata" dan "Rincian Kategori" untuk '
      'mengetahui capaian per kategori.',
      'Buka bagian ranking untuk melihat peringkat mahasantri.',
      'Gunakan perbandingan periode untuk melihat perubahan jumlah dan rata-rata nilai.',
    ],
    tip:
        'Ranking dihitung dari penilaian yang memiliki nilai numerik. '
        'Mahasantri tanpa nilai tidak ditampilkan.',
    target: GuideTarget.progressTab,
  ),
  GuideChapter(
    id: 'admin-rapor',
    title: 'Membuat Rapor & Laporan PDF',
    goal:
        'Membuat rapor individu atau laporan gabungan seluruh cabang dalam '
        'bentuk PDF.',
    steps: [
      'Dari Beranda, pilih "Rapor & Laporan PDF".',
      'Pilih "Rapor Individu" atau "Laporan Gabungan".',
      'Pilih mahasantri atau cabang yang ingin dilaporkan.',
      'Tekan tombol unduh, lalu simpan atau bagikan PDF.',
    ],
    tip:
        'Rapor memuat tanda tangan musyrifah penilai dan Direktur Rumah '
        "Qur'an Salima, Ustadzah Evi Fitriana Hanifa.",
    target: GuideTarget.report,
  ),
  GuideChapter(
    id: 'admin-pengguna',
    title: 'Mengelola Pengguna & Peran',
    goal: 'Mengatur role dan status aktif akun pengguna aplikasi.',
    steps: [
      'Buka Manajemen Data, lalu pilih "Pengguna & Peran".',
      'Cari pengguna berdasarkan nama atau email.',
      'Ubah role menjadi admin, musyrifah, atau mahasantri.',
      'Aktifkan atau nonaktifkan akun sesuai kebutuhan.',
    ],
    tip:
        'Role akun sendiri dikunci agar admin tidak menurunkan aksesnya '
        'sendiri secara tidak sengaja.',
    target: GuideTarget.adminUsers,
  ),
  GuideChapter(
    id: 'admin-audit',
    title: 'Membaca Audit Log',
    goal:
        'Menelusuri jejak koreksi dan penghapusan penilaian di seluruh cabang.',
    steps: [
      'Buka Manajemen Data, lalu pilih "Audit Log".',
      'Gunakan filter untuk melihat aksi koreksi atau penghapusan.',
      'Buka satu entri untuk melihat pengguna, waktu, data sebelum dan sesudah, serta alasan.',
    ],
    tip:
        'Audit log bersifat baca-saja. Entri dibuat otomatis oleh database '
        'setiap kali penilaian dikoreksi atau dihapus.',
    target: GuideTarget.auditLog,
  ),
];
