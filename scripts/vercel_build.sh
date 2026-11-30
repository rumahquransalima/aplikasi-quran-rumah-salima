#!/usr/bin/env bash
# Build Flutter Web untuk Vercel.
#
# Vercel build image tidak menyertakan Flutter, jadi SDK diunduh saat build.
# Kredensial Supabase dibaca dari environment variable project Vercel
# (Project Settings -> Environment Variables), bukan dari env.json yang
# tidak ikut ter-commit.
set -euo pipefail

FLUTTER_VERSION="${FLUTTER_VERSION:-3.47.9}"
SDK_DIR="${HOME}/flutter-sdk"

: "${SUPABASE_URL:?SUPABASE_URL belum diset di environment Vercel}"
if [ -z "${SUPABASE_PUBLISHABLE_KEY:-}" ] && [ -z "${SUPABASE_ANON_KEY:-}" ]; then
  echo "SUPABASE_PUBLISHABLE_KEY (atau SUPABASE_ANON_KEY) belum diset di environment Vercel." >&2
  exit 1
fi

if ! command -v flutter >/dev/null 2>&1; then
  if [ ! -x "${SDK_DIR}/bin/flutter" ]; then
    echo "Mengunduh Flutter ${FLUTTER_VERSION}..."
    curl -fsSL \
      "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" \
      | tar -xJ -C "${HOME}"
    mv "${HOME}/flutter" "${SDK_DIR}"
  fi
  export PATH="${SDK_DIR}/bin:${PATH}"
fi

# Build Vercel berjalan sebagai root sementara file SDK bisa dimiliki user lain,
# sehingga git menolak repo Flutter dengan "detected dubious ownership".
git config --global --add safe.directory "${SDK_DIR}"

flutter --version
flutter config --enable-web
flutter pub get

DEFINES=("--dart-define=SUPABASE_URL=${SUPABASE_URL}")
if [ -n "${SUPABASE_PUBLISHABLE_KEY:-}" ]; then
  DEFINES+=("--dart-define=SUPABASE_PUBLISHABLE_KEY=${SUPABASE_PUBLISHABLE_KEY}")
fi
if [ -n "${SUPABASE_ANON_KEY:-}" ]; then
  DEFINES+=("--dart-define=SUPABASE_ANON_KEY=${SUPABASE_ANON_KEY}")
fi

flutter build web --release ${DEFINES[@]+"${DEFINES[@]}"}
