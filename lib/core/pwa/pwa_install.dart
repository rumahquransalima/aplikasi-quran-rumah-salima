import 'pwa_install_platform_stub.dart'
    if (dart.library.js_interop) 'pwa_install_platform_web.dart' as platform;

/// Hasil permintaan instalasi PWA dari browser.
enum PwaInstallResult { accepted, dismissed, unavailable }

/// Jembatan tipis ke event `beforeinstallprompt` milik browser.
///
/// Implementasi web membaca objek `window.salimaPwa` yang disiapkan di
/// `web/index.html`; pada platform non-web semua kemampuan bernilai false.
abstract final class PwaInstall {
  static bool get isSupported => platform.isSupported;

  static bool get isStandalone => platform.isStandalone;

  static bool get canPrompt => platform.canPrompt;

  /// Safari di iPhone/iPad tidak punya prompt otomatis; perlu instruksi
  /// "Tambah ke Layar Utama" secara manual.
  static bool get isIosSafari => platform.isIosSafari;

  static Future<PwaInstallResult> prompt() async {
    final outcome = await platform.promptInstall();
    return switch (outcome) {
      'accepted' => PwaInstallResult.accepted,
      'dismissed' => PwaInstallResult.dismissed,
      _ => PwaInstallResult.unavailable,
    };
  }
}
