#!/usr/bin/env bash
# Build one universal release APK for the current pubspec version.
#
# Usage:
#   tools/release_apk.sh            # one universal APK
#   tools/release_apk.sh --print    # only print app name/version/build
#
# Environment:
#   VERBAMIX_OUT                   output directory for the APK
#   VERBAMIX_ARCHIVE               directory with build archives
#   VERBAMIX_ALLOW_DEBUG_SIGNING=1 allow a debug-signed test build
#   VERBAMIX_FORCE=1               overwrite an existing APK of this build
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_NAME="VerbaMix"
APP_NAME_PL="Mikser Słów"
PACKAGE_ID="pl.verbamix.app"
# Override these on another machine if the default directories do not exist.
OUT="${VERBAMIX_OUT:-$HOME/Pobrane}"
ARCHIVE="${VERBAMIX_ARCHIVE:-$HOME/Projekty/VerbaMix-APK}"

VERSION="$(awk '/^version:/ {print $2}' "$ROOT/pubspec.yaml" | cut -d+ -f1)"
BUILD="$(awk '/^version:/ {print $2}' "$ROOT/pubspec.yaml" | cut -d+ -f2)"

print_info() {
  echo "Aplikacja: $APP_NAME / $APP_NAME_PL"
  echo "Pakiet:    $PACKAGE_ID"
  echo "Wersja:    $VERSION"
  echo "Build:     $BUILD"
}

# Fails the release when the artifact would break the offline promise or carry
# the wrong signing key. Debug signing is an explicit opt-in for test builds.
verify_apk() {
  local apk="$1"
  local certs
  local perms

  for tool in aapt apksigner; do
    if ! command -v "$tool" >/dev/null 2>&1; then
      echo "Błąd: brak $tool w PATH (Android SDK build-tools)." >&2
      exit 1
    fi
  done

  if ! perms="$(aapt dump permissions "$apk" 2>&1)"; then
    echo "Błąd: nie można odczytać uprawnień $apk." >&2
    exit 1
  fi
  if grep -q 'android.permission.INTERNET' <<<"$perms"; then
    echo "Błąd: APK zawiera android.permission.INTERNET." >&2
    echo "Release musi pozostać offline." >&2
    exit 1
  fi

  if ! certs="$(apksigner verify --print-certs "$apk" 2>&1)"; then
    echo "Błąd: podpis APK nie weryfikuje się." >&2
    echo "$certs" >&2
    exit 1
  fi
  if grep -q 'CN=Android Debug' <<<"$certs"; then
    if [ "${VERBAMIX_ALLOW_DEBUG_SIGNING:-0}" != "1" ]; then
      echo "Błąd: APK jest podpisany kluczem debugowym." >&2
      echo "Dla świadomego builda testowego ustaw VERBAMIX_ALLOW_DEBUG_SIGNING=1." >&2
      exit 1
    fi
    echo "UWAGA: podpis debugowy (VERBAMIX_ALLOW_DEBUG_SIGNING=1)." >&2
  fi
}

if [ "${1:-}" = "--print" ]; then
  print_info
  exit 0
fi

mkdir -p "$OUT" "$ARCHIVE"
cd "$ROOT"

echo "== $APP_NAME / $APP_NAME_PL =="
print_info
echo

flutter build apk --release
SRC="build/app/outputs/flutter-apk/app-release.apk"
NAME="${APP_NAME}-${VERSION}-build${BUILD}-universal.apk"
DEST="$OUT/$NAME"

verify_apk "$SRC"

if [ -e "$DEST" ] || [ -e "$ARCHIVE/$NAME" ]; then
  if [ "${VERBAMIX_FORCE:-0}" != "1" ]; then
    echo "Błąd: $NAME już istnieje. Podbij build w pubspec.yaml albo ustaw" >&2
    echo "VERBAMIX_FORCE=1, jeśli naprawdę chcesz go nadpisać." >&2
    exit 1
  fi
  echo "UWAGA: nadpisuję istniejący $NAME (VERBAMIX_FORCE=1)." >&2
fi

cp "$SRC" "$DEST"
cp "$DEST" "$ARCHIVE/$NAME"
ln -sfn "$NAME" "$ARCHIVE/${APP_NAME}-latest-universal.apk"

echo
echo "Instalator: $DEST"
echo
echo "== SHA-256 =="
sha256sum "$DEST"

INFO="$ARCHIVE/BUILD-INFO-${VERSION}-build${BUILD}-universal.txt"
{
  print_info
  echo "Data: $(date -Iseconds)"
  echo
  echo "APK:"
  echo "  $(basename "$DEST")"
  echo
  sha256sum "$DEST"
  echo
  echo "Uprawnienia:"
  aapt dump permissions "$DEST" | sed 's/^/  /'
  echo
  echo "Podpis:"
  apksigner verify --print-certs "$DEST" | sed 's/^/  /'
} > "$INFO"

echo
echo "Informacje o buildzie: $INFO"
echo "Instalacja: adb install -r $DEST"
