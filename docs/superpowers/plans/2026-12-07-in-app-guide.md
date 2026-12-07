# Panduan In-App Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Menambahkan panduan penggunaan lengkap dan berurutan per role di dalam aplikasi, dengan progres dan tombol ke layar asli.

**Architecture:** Modul `features/guide` berisi model konten statis, penyimpanan progres lokal (`shared_preferences`), tiga layar (intro, daftar bab, isi bab), dan pemetaan target navigasi. First-run dipicu dari `MainShellScreen`; entry point permanen dari `ProfileTab`.

**Tech Stack:** Flutter, Material 3, `shared_preferences`, `flutter_test`.

**Spec:** `docs/superpowers/specs/2026-12-07-in-app-guide-design.md`

## Global Constraints

- Tanpa perubahan Supabase/RLS.
- Konten panduan statis di Dart, bukan backend.
- Progres per user, key `guide.completed.v1.<userId>` dan `guide.intro.v1.<userId>`.
- E2E existing harus tetap lolos; first-run guide bisa dimatikan lewat flag.
- Ikuti tema `AppColors` dan pola widget yang sudah ada.
- Jalankan `flutter analyze` dan `flutter test` sebelum menyatakan selesai.

## Review Focus

- First-run tidak muncul berulang untuk user yang sama.
- Progres tidak tercampur antar user.
- "Coba sekarang" ke tab menutup panduan lalu berpindah tab.
- E2E test lama tetap lolos.
- Setiap role punya konten lengkap, id unik, dan langkah terisi.

---

### Task 1: Dependency, model, dan konten panduan

**Files:**
- Modify: `pubspec.yaml`
- Create: `lib/features/guide/domain/guide_models.dart`
- Create: `lib/features/guide/domain/guide_content_admin.dart`
- Create: `lib/features/guide/domain/guide_content_musyrifah.dart`
- Create: `lib/features/guide/domain/guide_content_mahasantri.dart`
- Create: `lib/features/guide/domain/guide_content.dart`
- Test: `test/features/guide/guide_content_test.dart`

**Interfaces:**
- Produces: `GuideTarget` enum, `GuideChapter` class, `GuideContent.forRole(UserRole)`.
- Produces: `GuideContent.admin`, `.musyrifah`, `.mahasantri` lists.

- [ ] Tambahkan `shared_preferences: ^2.5.6` ke `pubspec.yaml`, jalankan `flutter pub get`.
- [ ] Buat model dan konten 14/9/7 bab.
- [ ] Tulis test konten: tiap role tidak kosong, id unik, title/goal/steps terisi.
- [ ] Jalankan `flutter test test/features/guide/guide_content_test.dart`.

### Task 2: Penyimpanan progres

**Files:**
- Create: `lib/features/guide/data/guide_progress_store.dart`
- Test: `test/features/guide/guide_progress_store_test.dart`

**Interfaces:**
- Produces: `GuideProgressStore.loadCompleted`, `saveCompleted`, `hasSeenIntro`, `markIntroSeen`.

- [ ] Tulis test dengan `SharedPreferences.setMockInitialValues({})`.
- [ ] Implementasikan store dengan key per user.
- [ ] Jalankan test.

### Task 3: Layar panduan

**Files:**
- Create: `lib/features/guide/presentation/guide_screen.dart`
- Create: `lib/features/guide/presentation/guide_chapter_screen.dart`
- Create: `lib/features/guide/presentation/guide_intro_screen.dart`
- Create: `lib/features/guide/presentation/guide_navigation.dart`
- Test: `test/features/guide/guide_screen_test.dart`

**Interfaces:**
- `GuideScreen({required AppUser user, required ValueChanged<int> onOpenTab, GuideProgressStore? progressStore})`
- `GuideChapterScreen({required AppUser user, required GuideChapter chapter, required ValueChanged<int> onOpenTab, GuideProgressStore? progressStore, VoidCallback? onCompleted})`
- `GuideIntroScreen({required AppUser user, required ValueChanged<int> onOpenTab, GuideProgressStore? progressStore})`

- [ ] Buat layar daftar bab dengan progress bar dan tombol lanjutkan.
- [ ] Buat layar bab dengan langkah, tips, "Coba sekarang", dan "Tandai Selesai".
- [ ] Buat layar intro first-run.
- [ ] Tulis widget test: buka bab, tandai selesai, progress bertambah.
- [ ] Jalankan test.

### Task 4: Integrasi first-run dan flag E2E

**Files:**
- Modify: `lib/app.dart`
- Modify: `lib/features/auth/presentation/auth_gate.dart`
- Modify: `lib/features/dashboard/presentation/main_shell_screen.dart`
- Modify: `integration_test/e2e_roles_test.dart`

**Interfaces:**
- `RumahQuranSalimaApp({bool enableFirstRunGuide = true})`
- `AuthGate({bool enableFirstRunGuide = true})`
- `MainShellScreen({required AppUser user, bool enableFirstRunGuide = true})`

- [ ] Teruskan flag dari app sampai shell.
- [ ] Tampilkan intro sekali setelah frame pertama, tandai setelah ditutup.
- [ ] E2E `startApp` mengirim `enableFirstRunGuide: false`.
- [ ] Jalankan widget test terkait.

### Task 5: Entry point Profil

**Files:**
- Modify: `lib/features/profile/presentation/profile_tab.dart`
- Modify: `lib/features/dashboard/presentation/main_shell_screen.dart`

**Interfaces:**
- `ProfileTab({required AppUser user, required ValueChanged<int> onOpenTab})`

- [ ] Tambah kartu "Panduan Penggunaan" untuk semua role.
- [ ] Teruskan `_selectTab` dari shell.
- [ ] Jalankan widget test Profil bila ada.

### Task 6: Verifikasi dan dokumentasi

**Files:**
- Modify: `README.md` atau `DOCS.md` (bagian panduan).

- [ ] Jalankan `flutter analyze`.
- [ ] Jalankan `flutter test`.
- [ ] Perbaiki temuan.
- [ ] Tambahkan catatan singkat fitur panduan di dokumentasi.
- [ ] Commit perubahan.
