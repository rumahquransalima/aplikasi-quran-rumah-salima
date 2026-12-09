import 'dart:js_interop';

/// Implementasi web yang memanggil API kecil dari `web/index.html`.
bool get isSupported => true;

@JS('salimaPwa.canPrompt')
external bool _canPrompt();

@JS('salimaPwa.isStandalone')
external bool _isStandalone();

@JS('salimaPwa.isIosSafari')
external bool _isIosSafari();

@JS('salimaPwa.promptInstall')
external JSPromise<JSString> _promptInstall();

bool get canPrompt {
  try {
    return _canPrompt();
  } catch (_) {
    return false;
  }
}

bool get isStandalone {
  try {
    return _isStandalone();
  } catch (_) {
    return false;
  }
}

bool get isIosSafari {
  try {
    return _isIosSafari();
  } catch (_) {
    return false;
  }
}

Future<String> promptInstall() async {
  try {
    final result = await _promptInstall().toDart;
    return result.toDart;
  } catch (_) {
    return 'unavailable';
  }
}
