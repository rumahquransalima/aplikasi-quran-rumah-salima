# Panduan In-App Rumah Qur'an Salima — Design

## Intent

Pengguna baru dari tiga role (admin, musyrifah, mahasantri) perlu panduan
penggunaan yang **lengkap dan berurutan**, langsung di dalam aplikasi. Panduan
harus bisa dipakai sambil mencoba fitur asli, bukan video/PDF terpisah.

## Goals

- Panduan lengkap per role, tersusun sebagai bab berurutan.
- Setiap bab berisi tujuan, langkah bernomor, tips, dan tombol "Coba sekarang"
  ke layar asli bila relevan.
- Progres belajar disimpan per user dan bisa dilanjutkan.
- Panduan muncul sekali saat login pertama, bisa dilewati, dan bisa dibuka
  kembali dari Profil.
- Tidak ada perubahan Supabase/RLS; seluruh progres disimpan lokal.
- Tidak mengganggu E2E test yang sudah ada.

## Non-goals

- Video tutorial, rekaman E2E, atau hosting media.
- Tour spotlight yang menyorot setiap tombol.
- Deteksi otomatis status setup admin dari data server.
- CMS / editor konten panduan.
- Analitik penggunaan panduan.

## Constraints

- Flutter + Material 3, mengikuti tema `AppColors` dan pola widget yang ada.
- `shared_preferences` untuk progres dan status first-run.
- Konten panduan statis di Dart; tanpa backend.
- E2E test harus tetap berjalan; first-run guide bisa dimatikan lewat flag.
- Tidak boleh mengubah perilaku fitur yang sudah ada.

## Approaches Considered

1. **Quick guide 3 kartu** — cepat dibuat, tetapi tidak memenuhi kebutuhan
   "lengkap dan urut".
2. **Panduan lengkap berurutan (dipilih)** — bab per role, progres, deep link.
3. **Rekaman E2E** — murah karena tes sudah ada, tetapi pasif, memakai data
   tes, dan bukan panduan yang bisa dibuka kapan saja di aplikasi.
4. **Coach-mark spotlight** — menarik, tetapi rapuh saat UI berubah dan panjang
   untuk aplikasi dengan banyak menu.

Pilihan 2 memberi pengalaman belajar langsung, tahan perubahan UI, dan tidak
memerlukan media eksternal.

## Design

### Struktur konten

Model:

```dart
enum GuideTarget {
  homeTab, historyTab, progressTab, profileTab,
  assessmentFormZiyadah, assessmentFormMurojaah,
  assessmentFormTahsin, assessmentFormTashih,
  assessmentFormTasmi, assessmentFormJuziah,
  report, adminHub, adminBranches, adminStudents,
  adminUsers, adminAssignments, adminPeriods,
  adminRubrics, auditLog,
}

class GuideChapter {
  final String id;
  final String title;
  final String goal;
  final List<String> steps;
  final String? tip;
  final GuideTarget? target;
}
```

Konten dipisah per role:

- `guide_content_admin.dart` — 14 bab.
- `guide_content_musyrifah.dart` — 9 bab.
- `guide_content_mahasantri.dart` — 7 bab.
- `guide_content.dart` — memilih konten berdasarkan `UserRole`.

Urutan bab mengikuti alur kerja nyata, dari setup/login sampai laporan.

### Layar

1. **GuideIntroScreen** — muncul sekali setelah login pertama. Menampilkan
   ringkasan, daftar bab, tombol "Mulai dari Bab 1" dan "Lewati".
2. **GuideScreen** — daftar bab + progress bar + tombol lanjutkan. Bisa dibuka
   dari Profil → Panduan Penggunaan.
3. **GuideChapterScreen** — tujuan, langkah bernomor, tips, tombol
   "Coba sekarang", dan tombol "Tandai Selesai".

### Progres

`GuideProgressStore`:

```dart
Future<Set<String>> loadCompleted(String userId);
Future<void> saveCompleted(String userId, Set<String> chapterIds);
Future<bool> hasSeenIntro(String userId);
Future<void> markIntroSeen(String userId);
```

Key `shared_preferences`:

- `guide.completed.v1.<userId>` — `List<String>` id bab selesai.
- `guide.intro.v1.<userId>` — `bool`.

Progres per user, sehingga beberapa akun di satu perangkat tidak saling
mengganggu.

### First-run

`MainShellScreen` mengecek status intro setelah frame pertama. Jika belum
pernah, buka `GuideIntroScreen`. Setelah intro ditutup (mulai atau lewati),
status ditandai. Flag `enableFirstRunGuide` (default `true`) diteruskan dari
`RumahQuranSalimaApp` → `AuthGate` → `MainShellScreen`; E2E test mengirim
`false`.

### Navigasi "Coba sekarang"

- Target tab: tutup panduan sampai route pertama, lalu panggil `onOpenTab`.
- Target layar: push layar asli di atas panduan; kembali lagi ke bab.
- `GuideScreen` menerima `AppUser user` dan `ValueChanged<int> onOpenTab`.

### Entry point

- Profil → kartu "Panduan Penggunaan" untuk semua role.
- First-run setelah login.

## Review Focus

- Panduan first-run tidak muncul berulang untuk user yang sama.
- Progres tidak tercampur antar user di perangkat yang sama.
- "Coba sekarang" ke tab menutup panduan dan berpindah tab dengan benar.
- E2E test lama tetap lolos setelah fitur ditambahkan.
- Konten setiap role tidak kosong, id unik, dan langkahnya terisi.
