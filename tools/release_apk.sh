#!/usr/bin/env bash
# Build one universal release APK for the current pubspec version.
#
# Usage:
#   tools/release_apk.sh            # one universal APK
#   tools/release_apk.sh --print    # only print app name/version/build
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
} > "$INFO"

echo
echo "Informacje o buildzie: $INFO"
echo "Instalacja: adb install -r $DEST"
