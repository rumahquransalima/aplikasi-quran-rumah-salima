#!/usr/bin/env bash
# Build APK release dengan konfigurasi dari env.json dan nama file proyek.
#
# Pemakaian:
#   ./scripts/build_apk.sh
#   APK_NAME=NamaLain ./scripts/build_apk.sh
#
# Flutter selalu menamai hasil build `app-release.apk`; skrip ini memindahkannya
# menjadi `<APK_NAME>.apk` di folder output yang sama.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
ENV_FILE="${ENV_FILE:-$ROOT_DIR/env.json}"
APK_NAME="${APK_NAME:-RumahQuranSalima}"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "Gagal: $ENV_FILE tidak ditemukan." >&2
  echo "Salin env.example.json menjadi env.json lalu isi URL dan key server." >&2
  exit 1
fi

cd "$ROOT_DIR"
flutter build apk --release --dart-define-from-file="$ENV_FILE" "$@"

OUT_DIR="$ROOT_DIR/build/app/outputs/flutter-apk"
SOURCE_APK="$OUT_DIR/app-release.apk"
NAMED_APK="$OUT_DIR/$APK_NAME.apk"

if [[ ! -f "$SOURCE_APK" ]]; then
  echo "Gagal: $SOURCE_APK tidak ditemukan setelah build." >&2
  exit 1
fi

mv "$SOURCE_APK" "$NAMED_APK"
echo "APK siap: $NAMED_APK"
