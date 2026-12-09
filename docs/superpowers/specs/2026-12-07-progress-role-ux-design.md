# Desain UX Perkembangan per Peran — Rumah Qur'an Salima

Tanggal: 2026-12-07
Status: disetujui dan diimplementasikan
Pemilik: Tim Rumah Qur'an Salima

## 1. Intent dan Alasan

Menu **Perkembangan** saat ini memakai satu layout untuk Admin, Musyrifah, dan
Mahasantri. Perbedaan peran hanya terlihat pada satu baris subtitle dan
visibilitas kartu ranking. Akibatnya:

- Admin tidak mendapat gambaran lintas cabang, padahal tugasnya mengawasi empat
  cabang.
- Musyrifah tidak mendapat daftar santri yang perlu perhatian, padahal itu
  tindakan paling berguna bagi pendamping.
- Mahasantri tidak melihat ranking pribadi sama sekali, padahal `DOCS.md` §5.3
  menjanjikan "tren dan ranking pribadi".
- Filter menumpuk di atas insight, dan sebagian kartu mengabaikan filter
  kategori sehingga angka tidak konsisten.

Tujuan perubahan: **setiap peran langsung melihat jawaban atas pertanyaan
utamanya**, tanpa mengorbankan aturan privasi yang sudah ditegakkan RLS.

## 2. Goals

1. Admin melihat perbandingan performa antar cabang dan peringkat per cabang.
2. Musyrifah melihat fokus cabang tugas dan daftar santri yang perlu perhatian.
3. Mahasantri melihat perkembangan pribadi dan posisi pribadi tanpa data santri
   lain.
4. Semua kartu memakai filter yang sama (periode, cabang, kategori).
5. Insight tampil lebih dulu; filter diringkas menjadi satu baris.
6. Copy antarmuka benar untuk setiap peran.

## 3. Non-Goals

- Tidak menambah fitur baru di luar menu Perkembangan.
- Tidak mengubah skema tabel yang sudah ada.
- Tidak mengubah aturan RLS tabel yang sudah ada.
- Tidak membuat laporan PDF baru.
- Tidak menambah database lokal.
- Tidak melakukan refactor besar di luar file Perkembangan.

## 4. Anti-Goals

- Menampilkan nama/nilai santri lain kepada Mahasantri.
- Menghitung ranking dari data yang tidak boleh dibaca peran tersebut.
- Menampilkan angka yang berbeda sumber padahal filter terlihat sama.
- Menambah dropdown/chip baru yang mendorong grafik makin jauh ke bawah.

## 5. Constraints

- Dokumen proyek (`DOCS.md`, schema, roadmap) adalah sumber kebenaran.
- Otorisasi tetap di server (RLS + RPC `security definer` yang dibatasi).
- Flutter 3.47.9, Material 3, `fl_chart`, `flutter_bloc`/repository pattern yang
  sudah ada.
- Data diambil lewat `AssessmentRepository`; UI tidak memanggil Supabase
  langsung.
- Working tree sedang berisi perubahan belum di-commit. Implementasi harus
  mempertahankan perubahan yang ada, bukan menimpa.
- Perintah Flutter memerlukan `export PATH="$HOME/development/flutter/bin:$PATH"`.

## 6. Pendekatan yang Dipertimbangkan

### A. Polish layout yang ada

Perbaiki copy, rapikan filter, samakan sumber data filter, beri label cabang pada
ranking Admin, ganti ranking Mahasantri dengan pencapaian pribadi.

- Kelebihan: diff kecil, risiko rendah, cepat.
- Kekurangan: struktur tetap sama; Admin dan Musyrifah masih melihat kartu yang
  sama; tidak ada "perlu perhatian" atau perbandingan cabang.

### B. Dashboard per peran — **dipilih**

Satu kerangka halaman, konten dan urutan kartu berbeda per peran. Filter
diringkas menjadi satu baris. Mahasantri mendapat kartu posisi pribadi dari RPC
baru yang hanya mengembalikan agregat.

- Kelebihan: menjawab pertanyaan utama tiap peran; tetap memakai komponen dan
  data yang ada; bisa diuji per peran.
- Kekurangan: perubahan UI cukup besar; butuh satu migration RPC baru.

### C. Hub analitik + drill-down

Semua dari B, ditambah tap ke detail santri/cabang, perbandingan antar cabang
lebih dalam, dan RPC agregasi tambahan.

- Kelebihan: paling lengkap.
- Kekurangan: effort dan risiko paling besar; menambah scope backend dan
  navigasi baru.

**Keputusan:** B. C dicatat sebagai pengembangan lanjutan, bukan bagian
pekerjaan ini.

## 7. Keputusan Desain

### 7.1 Kerangka halaman

Urutan umum:

1. Header: eyebrow `LAPORAN`, judul `Perkembangan`, subtitle sesuai peran, tombol
   muat ulang.
2. `ProgressFilterBar`: chip filter ringkas dalam `Wrap` sehingga label panjang
   tidak terpotong dan tetap dapat diketuk pada layar sempit.
3. Konten sesuai peran.
4. Grafik dan distribusi.
5. Perbandingan periode bila periode dipilih.

Filter yang tersedia:

- **Periode akademik**: semua peran. Default periode default (perilaku sekarang).
- **Cabang**: Admin selalu; Musyrifah hanya bila punya lebih dari satu cabang
  tugas. Label "Semua cabang" untuk Admin, "Semua cabang tugas" untuk Musyrifah.
- **Kategori**: semua peran, di dalam bottom sheet (bukan 7 chip di badan
  halaman).

Setiap chip menampilkan nilai aktif, mis. `Periode: Semester Ganjil 2026/2027`.
Mengetuk chip membuka bottom sheet berisi pilihan. Perubahan periode/cabang
memuat ulang data; perubahan kategori cukup memfilter di memori, kecuali RPC
posisi Mahasantri yang dipanggil ulang.

### 7.2 Subtitle per peran

- Admin: `Ringkasan perkembangan seluruh cabang.`
- Musyrifah satu cabang: `Perkembangan cabang <nama cabang>.`
- Musyrifah banyak cabang: `Perkembangan cabang tugas Anda.`
- Mahasantri: `Tren dan posisi pribadi Anda.`

### 7.3 Admin

Kartu berurutan:

1. **Ringkasan**: jumlah penilaian, rata-rata nilai, jumlah cabang dengan data.
2. **Perbandingan Cabang**: satu baris per cabang berisi nama cabang, rata-rata,
   jumlah penilaian, jumlah santri dinilai, dan bar kemajuan. Diurutkan dari
   rata-rata tertinggi. Hanya cabang yang punya data yang ditampilkan.
   Pengelompokan memakai `assessments.branch_id` (snapshot cabang saat dinilai),
   bukan cabang santri saat ini. Ini konsisten dengan RLS dan menjaga riwayat
   tetap di cabang asal ketika santri pindah.
3. **Tren** (6 bulan, lihat §7.7).
4. **Peringkat per Cabang**: bila "Semua cabang" dipilih, tampilkan top 3 per
   cabang dengan judul cabang. Bila satu cabang dipilih, tampilkan top 5 cabang
   tersebut. Subtitle menyebut cakupan dan sumber nilai numerik.
5. **Perbandingan Periode**.
6. **Distribusi Predikat**.
7. **Komposisi Kategori**.

### 7.4 Musyrifah

Kartu berurutan:

1. **Ringkasan**: jumlah penilaian, rata-rata nilai, jumlah santri dinilai.
2. **Perlu Perhatian**: maksimal 5 santri dengan alasan:
   - nilai menurun ≥ 5 poin dibanding periode sebelumnya;
   - rata-rata nilai < 75;
   - belum ada penilaian pada filter/periode ini;
   - penilaian terakhir > 30 hari lalu (dihitung dari akhir periode terpilih,
     atau `DateTime.now()` bila "Semua periode").
   Setiap baris menampilkan nama, cabang (bila multi-cabang), nilai, dan chip
   alasan. Bila tidak ada yang perlu perhatian, tampilkan pesan positif singkat.

   Aturan pasti:

   - "Menurun" = rata-rata nilai numerik santri pada periode terpilih dikurangi
     rata-rata periode sebelumnya, keduanya memakai filter kategori yang sama.
     Aturan ini dilewati bila tidak ada periode sebelumnya (termasuk "Semua
     periode").
   - "Belum dinilai" = santri aktif di roster tidak punya penilaian pada filter
     yang dipilih. Untuk "Semua periode", artinya belum punya penilaian sama
     sekali.
   - "Terakhir dinilai > 30 hari" memakai jangkar akhir periode terpilih, atau
     `DateTime.now()` bila "Semua periode".
   - Satu santri hanya mendapat satu alasan, dengan prioritas:
     menurun → nilai rendah → belum dinilai → sudah lama tidak dinilai.
   - Urutan tampilan mengikuti prioritas tersebut; di dalam kelompok menurun
     urutkan delta paling negatif, nilai rendah urutkan rata-rata terendah,
     belum dinilai urutkan nama, sudah lama urutkan tanggal penilaian terlama.
   - Roster difilter `isActive = true` dan, bila filter cabang aktif, hanya
     cabang tersebut.

3. **Tren**.
4. **Peringkat Cabang**: top 5. Bila multi-cabang dan "Semua cabang tugas"
   dipilih, kelompokkan top 3 per cabang.
5. **Perbandingan Periode**.
6. **Distribusi Predikat**.
7. **Komposisi Kategori**.

Ambang batas 75/5 poin/30 hari adalah nilai awal; dikumpulkan sebagai konstanta
di domain agar mudah diubah.

### 7.5 Mahasantri

Kartu berurutan:

1. **Ringkasan Pribadi**: jumlah penilaian, rata-rata, predikat dominan.
2. **Posisi Anda**: dari RPC `get_my_progress_position`.
   - Tampilkan `Peringkat #X dari Y mahasantri` di cabang sendiri.
   - Tampilkan rata-rata pribadi dan rata-rata cabang sebagai pembanding.
   - Subtitle: `Di cabang Anda, berdasarkan rata-rata nilai numerik pada filter ini.`
   - Bila tidak ada nilai numerik: `Belum ada nilai numerik untuk menentukan posisi.`
   - Tidak menampilkan nama, nilai, atau peringkat santri lain.
3. **Tren**.
4. **Perbandingan Periode**.
5. **Distribusi Predikat**.
6. **Komposisi Kategori**.

Mahasantri tidak melihat Perbandingan Cabang, Perlu Perhatian, atau Peringkat
santri lain.

Bila akun Mahasantri belum terhubung ke baris `students` (atau barisnya
nonaktif), `branches` kosong. Dalam keadaan ini:

- Jangan tampilkan kartu Posisi, Tren, atau ringkasan angka.
- Tampilkan pesan: `Akun Anda belum terhubung ke data mahasantri. Hubungi admin
  untuk menautkan akun.`
- Tetap tampilkan tombol muat ulang dan filter periode/kategori agar pengguna
  bisa mencoba lagi setelah admin menautkan akun.

### 7.6 Konsistensi filter

Semua kartu memakai `filtered` (hasil filter kategori) untuk data periode aktif,
dan `filteredPrevious` untuk periode sebelumnya. Ini memperbaiki
`_RankingCard` dan `_PeriodComparisonCard` yang saat ini memakai data tanpa
filter kategori.

RPC posisi menerima `p_category` sehingga posisi Mahasantri ikut filter
kategori.

### 7.7 Tren mengikuti periode

`ProgressAnalytics.monthlyTrend` saat ini selalu berjangkar `DateTime.now()`.
Desain baru:

- Bila periode dipilih: jangkar = `min(period.endDate, DateTime.now())`.
- Bila "Semua periode": jangkar = tanggal penilaian terbaru pada data terfilter;
  bila kosong, `DateTime.now()`.

Tujuannya agar periode historis tidak menampilkan enam bulan kosong.

### 7.8 Empty state per peran

- Admin: `Belum ada penilaian pada filter ini.`
- Musyrifah: `Belum ada penilaian santri cabang Anda pada filter ini.`
- Mahasantri: `Belum ada penilaian untuk Anda pada filter ini.`

## 8. RPC Posisi Pribadi

Migration baru:
`supabase/migrations/20261207120000_progress_position_rpc.sql`

```sql
create or replace function public.get_my_progress_position(
  p_from date default null,
  p_to date default null,
  p_category public.assessment_category default null
)
returns table (
  position integer,
  total_students integer,
  average_score numeric,
  cohort_average numeric
)
language sql
stable
security definer
set search_path = ''
as $$ ... $$;
```

- **Posisi pribadi**: kohort = santri aktif yang **saat ini** satu cabang dengan
  pemanggil (`students.branch_id`). Nilai pemanggil = seluruh penilaiannya pada
  filter, termasuk penilaian dari cabang lama bila ia pernah pindah. Setelah
  pindah cabang, posisi dihitung terhadap rekan di cabang baru.
- **Roster, "belum dinilai", dan cakupan santri**: memakai `students.branch_id`
  saat ini dan hanya `is_active = true`. Santri yang pindah bisa muncul sebagai
  "belum dinilai" di cabang barunya, sementara penilaian lamanya tetap dihitung
  di cabang lama. Ini adalah representasi histori yang benar, bukan bug.

- Cari baris `students` aktif milik `auth.uid()`.
- Ambil rekan **satu cabang** yang aktif dan punya `numeric_score` pada rentang
  dan kategori yang diminta.
- `position` = 1 + jumlah rekan dengan rata-rata lebih tinggi (seri berbagi
  peringkat).
- `cohort_average` = rata-rata dari rata-rata tiap santri.
- Bila pemanggil tidak punya nilai numerik, kembalikan **nol baris**.
- Hanya agregat; tidak pernah mengembalikan nama, id santri lain, atau nilai
  individu.
- `revoke all ... from public, anon`; `grant execute ... to authenticated`.

Kontrak repository:

```dart
Future<StudentProgressPosition?> fetchMyProgressPosition({
  DateTime? from,
  DateTime? to,
  AssessmentCategory? category,
});
```

`StudentProgressPosition` berisi `position`, `totalStudents`, `averageScore`,
`cohortAverage`.

## 9. Perubahan Domain dan Analitik

Di `progress_analytics.dart`:

- `BranchSummary` dan `branchSummaries(...)`.
- `AttentionReason` dan `StudentAttentionEntry`.
- `studentsNeedingAttention(...)` dengan ambang 75 / 5 / 30 hari.
- `StudentProgressPosition`.
- `monthlyTrend` tetap, tetapi pemanggil mengirim `now`.

Semua fungsi murni dan dapat diuji tanpa widget.

## 10. Komponen UI

Diubah:

- `lib/features/progress/presentation/progress_tab.dart` — state, filter,
  komposisi per peran, copy.

Ditambah:

- `lib/features/progress/presentation/widgets/progress_filter_bar.dart`
- `lib/features/progress/presentation/widgets/branch_comparison_card.dart`
- `lib/features/progress/presentation/widgets/attention_card.dart`
- `lib/features/progress/presentation/widgets/my_position_card.dart`

Kartu lama (tren, predikat, kategori, ranking, perbandingan periode) tetap di
`progress_tab.dart` dengan penyesuaian filter dan pengelompokan cabang.

Komponen memakai token `AppColors`, `AppMotion`, `Card`, dan `EmptyState` yang
sudah ada. Tidak ada warna atau gaya baru di luar token.

## 11. Data dan Pemuatan

`_load()` mengambil:

1. Periode akademik (sekali).
2. Penilaian periode aktif.
3. Penilaian periode sebelumnya (bila ada).
4. Daftar santri (`fetchStudents()`) untuk Admin/Musyrifah, dipakai untuk
   hitungan "santri dinilai", cakupan cabang, dan "belum dinilai".
5. Posisi pribadi untuk Mahasantri (RPC).

Panggilan 2–5 dijalankan paralel dengan `Future.wait` agar waktu muat tidak
bertambah. Kegagalan daftar santri tidak boleh menggagalkan grafik; bila gagal,
kartu yang membutuhkan roster memakai data penilaian saja.

Roster dari `fetchStudents()` difilter `isActive = true` sebelum dipakai untuk
hitungan "santri dinilai", cakupan cabang, dan "belum dinilai".

`fetchAllAssessments` saat ini berhenti diam-diam pada 20.000 baris. Untuk
Perkembangan, tambahkan varian `fetchAllAssessmentsResult` yang mengembalikan
`List<Assessment>` beserta `truncated` (mengambil satu halaman ekstra untuk
mendeteksi). Bila `truncated`, tampilkan banner:

> `Data pada filter ini sangat banyak. Angka dihitung dari 20.000 penilaian
> terbaru; persempit periode atau cabang untuk hasil lengkap.`

Metode lama tetap dipakai laporan agar tidak mengubah perilaku di luar
Perkembangan.

## 12. Testing dan Verifikasi

Unit test (`test/features/progress/`):

- `branchSummaries`: agregasi per cabang, urutan, cabang tanpa data.
- `studentsNeedingAttention`: menurun, nilai rendah, belum dinilai, stale,
  batas 5, tanpa duplikasi.
- `monthlyTrend` dengan jangkar periode historis.
- Format posisi.

SQL test (PGlite):

- Repo ini belum punya harness SQL yang di-commit. Pengujian memakai harness
  sementara di `/tmp/opencode/pglite-test` (dibuat saat verifikasi migration
  sebelumnya) dan tidak menambah dependency produk.
- Mahasantri cabang A mendapat posisi hanya dari rekan cabang A.
- Mahasantri cabang B tidak tercampur.
- Filter periode dan kategori berpengaruh.
- Mahasantri tanpa nilai numerik mendapat nol baris.
- Anon tidak boleh mengeksekusi RPC.
- RPC tidak mengembalikan nama/nilai individu.
- Santri yang pindah cabang: penilaian lama tetap di cabang asal, posisi
  memakai rekan cabang saat ini.

Widget/E2E:

- Admin melihat `Perbandingan Cabang` dan `Peringkat per Cabang`.
- Musyrifah melihat `Perlu Perhatian` dan `Peringkat Cabang`.
- Mahasantri melihat `Posisi Anda`, tidak melihat `Perlu Perhatian` atau
  `Perbandingan Cabang`.
- Filter kategori mengubah ranking dan perbandingan periode.

Perintah verifikasi:

```bash
export PATH="$HOME/development/flutter/bin:$PATH"
flutter analyze
flutter test
```

E2E opsional di desktop:

```bash
flutter test integration_test/e2e_roles_test.dart -d linux
```

## 13. Dokumentasi

- `DOCS.md` §5.1–5.3 diperbarui agar cocok dengan perilaku baru.
- `docs/SUPABASE_SETUP.md` menambah migration baru dan contoh pemanggilan RPC.
- `README.md` tidak perlu diubah.

## 14. Risiko dan Mitigasi

| Risiko | Mitigasi |
|---|---|
| RPC membocorkan data santri lain | Hanya agregat; diuji dengan PGlite; `security definer` dibatasi `search_path` |
| Roster besar memperlambat Admin | Panggilan paralel; roster hanya untuk non-mahasantri; kegagalan roster tidak memblokir grafik |
| Ranking berubah arti karena filter kategori | Semua kartu memakai sumber data yang sama; diuji |
| Layout baru terlalu padat di ponsel | Filter jadi satu baris; kartu per peran; diuji di lebar ponsel |
| Perubahan menimpa pekerjaan user | Edit bertarget, tidak reset; cek diff sebelum commit |
| Ambang 75/5/30 terasa arbitrer | Dikumpulkan sebagai konstanta domain dan didokumentasikan |

## 15. Yang Diserahkan ke Builder

- Nama widget privat dan struktur file akhir.
- Apakah `fetchStudents()` dipanggil untuk Mahasantri (desain: tidak).
- Detail animasi/transisi bottom sheet.
- Pemilihan ikon Material yang konsisten.
- Penyesuaian kecil tata letak agar tidak overflow.
- Penambahan data uji bila diperlukan untuk memperlihatkan tiga peran.

## 16. Definisi Selesai

- Tiga peran melihat konten yang berbeda dan relevan.
- Tidak ada kartu yang mengabaikan filter kategori.
- Mahasantri melihat posisi pribadi tanpa data santri lain.
- `flutter analyze` bersih, `flutter test` lulus, dan pengujian SQL RPC lulus.
- `DOCS.md` dan `docs/SUPABASE_SETUP.md` diperbarui.

## 17. Keputusan Builder Setelah Review

Enam hal berikut diputuskan agar rencana tidak bergantung pada tebakan. Semua
dapat dikoreksi sebelum implementasi.

1. **Cabang setelah pindah.** Agregasi penilaian memakai
   `assessments.branch_id` (snapshot). Roster, cakupan, dan "belum dinilai"
   memakai `students.branch_id` saat ini. Posisi pribadi membandingkan dengan
   rekan cabang saat ini, tetapi nilai pemanggil mencakup seluruh penilaiannya
   pada filter. Alasan: schema sudah menetapkan snapshot, dan RLS juga memakai
   snapshot.
2. **Definisi menurun.** Rata-rata per santri periode terpilih vs periode
   sebelumnya, dengan filter kategori sama. Dilewati bila tidak ada periode
   sebelumnya.
3. **Harness SQL.** Memakai harness PGlite sementara di
   `/tmp/opencode/pglite-test`, tidak di-commit, tidak menambah dependency
   aplikasi.
4. **Urutan Perlu Perhatian.** Menurun (delta paling negatif) → nilai rendah
   (rata-rata terendah) → belum dinilai (nama) → lama tidak dinilai (tanggal
   terlama). Satu alasan per santri, maksimal 5.
5. **Mahasantri tanpa baris `students`.** Tampilkan pesan "Akun Anda belum
   terhubung ke data mahasantri. Hubungi admin." dan sembunyikan kartu angka.
   Roster selalu difilter `isActive`.
6. **Batas 20.000 baris.** Tambahkan `fetchAllAssessmentsResult` dengan flag
   `truncated` dan banner peringatan. Metode lama tidak diubah agar laporan
   tetap berperilaku sama.

