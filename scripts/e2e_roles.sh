#!/usr/bin/env bash
# Jalankan E2E UI semua role dengan backend palsu (tanpa Supabase).
#
# Butuh desktop Linux (GTK). Setiap langkah diberi jeda agar alur antar role
# bisa ditonton langsung di jendela aplikasi.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$ROOT_DIR"
exec flutter test integration_test/e2e_roles_test.dart -d linux "$@"
