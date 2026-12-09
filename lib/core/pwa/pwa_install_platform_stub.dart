/// Implementasi non-web: aplikasi native tidak membutuhkan prompt PWA.
bool get isSupported => false;

bool get isStandalone => false;

bool get canPrompt => false;

bool get isIosSafari => false;

Future<String> promptInstall() async => 'unavailable';
