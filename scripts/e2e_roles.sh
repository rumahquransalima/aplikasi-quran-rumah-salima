#!/usr/bin/env bash
# Jalankan E2E UI semua role dengan backend palsu (tanpa Supabase).
#
# Butuh desktop Linux (GTK). Setiap langkah diberi jeda agar alur antar role
# bisa ditonton langsung di jendela aplikasi.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$ROOT_DIR"

# Progres panduan disimpan di shared_preferences. Hapus agar setiap run mulai
# dari keadaan bersih dan bab "Tandai Selesai" selalu tersedia.
PREFS_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"
rm -f "$PREFS_DIR/com.rumahquransalima.rumah_quran_salima/shared_preferences.json"

exec flutter test integration_test/e2e_roles_test.dart -d linux "$@"
