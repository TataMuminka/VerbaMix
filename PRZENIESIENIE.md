# Przeniesienie VerbaMix na inną maszynę

Ten dokument opisuje, co przenosić, czego nie przenosić i jak odtworzyć build
na nowym komputerze. Nowy agent powinien najpierw przeczytać
`DLA_AGENTA.md`.

- Wersja: **0.10.0**
- Build: **18**
- Pakiet: `pl.verbamix.app`
- Data przygotowania pakietu: **2026-11-19**

## Co jest w pakiecie

Obok archiwum źródłowego w katalogu pakietu znajdują się:

- `VerbaMix-source-<wersja>-build<build>.tar.gz` — czyste źródła projektu,
- `VerbaMix-<wersja>-build<build>-universal.apk` — gotowy instalator z tego samego
  źródła (podpisany kluczem debugowym),
- `BUILD-INFO-0.10.0-build18-universal.txt` — informacje o buildzie,
- `SHA256SUMS.txt` — sumy kontrolne plików pakietu.

Archiwum źródłowe zawiera m.in. `lib/`, `assets/`, `android/`, `test/`,
`tools/`, `fastlane/`, `fdroiddata/`, `pubspec.yaml`, `pubspec.lock`, licencje
i ten dokument.

## Czego nie ma w archiwum

Celowo wykluczono pliki lokalne i generowane:

- `build/`, `.dart_tool/`, `android/.gradle/`, `android/.kotlin/`,
- `android/local.properties` (ścieżki do lokalnego Fluttera i Android SDK),
- `.flutter-plugins-dependencies`,
- pliki APK/AAB, keystore, `key.properties`, logi i pliki IDE.

Nie przenoś `local.properties` ze starej maszyny — Flutter/Android Studio
utworzą go ponownie z lokalnymi ścieżkami. Kluczy podpisujących nie ma w
projekcie; release jest nadal podpisany kluczem debugowym.

## Wymagania na nowej maszynie

- Flutter **3.47.9** (stable) lub zgodny,
- Dart **3.13.7**,
- JDK **17**,
- Android SDK z compile/target SDK **36** (minSdk 24),
- Python **3** do walidatora słowników,
- opcjonalnie `adb` do instalacji APK.

Po instalacji:

```bash
flutter doctor
flutter doctor --android-licenses   # jeśli SDK wymaga akceptacji licencji
```

## Przeniesienie i pierwszy build

1. Skopiuj cały katalog pakietu na nową maszynę.
2. Rozpakuj źródła:

```bash
tar -xzf VerbaMix-source-*.tar.gz
cd VerbaMix
```

3. Pobierz zależności dokładnie z `pubspec.lock`:

```bash
flutter pub get
```

4. Sprawdź projekt:

```bash
flutter analyze
flutter test
python3 tools/check_wordlists.py
dart format --output=none --set-exit-if-changed lib test
```

Oczekiwane wyniki dla tej wersji:

- `flutter analyze` — `No issues found!`
- `flutter test` — **39 testów**, wszystkie przechodzą,
- `python3 tools/check_wordlists.py` — `All word lists are valid.`
- formatowanie — `0 changed`.

5. Zbuduj wersję debug (opcjonalnie):

```bash
flutter build apk --debug
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

6. Zbuduj uniwersalny instalator release:

```bash
./tools/release_apk.sh
```

Domyślnie skrypt zapisuje APK w `~/Pobrane` i kopię informacji w
`~/Projekty/VerbaMix-APK`. Na innej maszynie możesz wskazać własne katalogi:

```bash
VERBAMIX_OUT="$HOME/Downloads" \
VERBAMIX_ARCHIVE="$HOME/VerbaMix-builds" \
./tools/release_apk.sh
```

Skrypt tworzy katalogi, jeśli ich nie ma. Wersja i build są odczytywane z
`pubspec.yaml`.

## Ważne informacje o projekcie

- Release **nie ma uprawnienia `INTERNET`**; nie ma analityki, reklam ani
  trackerów.
- `pubspec.lock` jest częścią projektu — nie uruchamiaj `flutter pub upgrade`
  bez świadomej decyzji.
- `characters` 1.4.1 jest bezpośrednią zależnością (BSD-3-Clause); wcześniej
  było zależnością tranzytywną Fluttera.
- Słowniki w `assets/wordlists/` są już wygenerowane i wystarczają do builda.
  Pliki źródłowe FrequencyWords/OpenSubtitles używane do ich regeneracji nie
  są częścią repo; do ponownej generacji potrzebne są zewnętrzne dane.
- `tools/data/names-places.txt` i `tools/data/profanity.json` to wewnętrzne
  blocklisty walidatora. Nie są pakowane do APK.
- `fastlane/` i `fdroiddata/` to metadane sklepowe/F-Droid. Adresy w
  `fdroiddata/pl.verbamix.app.yml` są nadal przykładowe; F-Droid nie zostało
  zgłoszone.
- Projekt nie ma zainicjalizowanego repozytorium Git. Po przeniesieniu warto
  założyć repo i zrobić pierwszy commit, aby mieć historię zmian.

## Weryfikacja gotowego APK

Po zbudowaniu sprawdź:

```bash
aapt dump badging build/app/outputs/flutter-apk/app-release.apk | head -3
unzip -l build/app/outputs/flutter-apk/app-release.apk | grep -i profanity || true
```

Oczekiwane:

- `versionName='0.10.0'`, `versionCode='18'`,
- brak plików `*_profanity*` w APK,
- w manifeście release brak `android.permission.INTERNET`.

## Sumy kontrolne

Sumy SHA-256 archiwum, APK, build-info i tego dokumentu znajdują się w
`SHA256SUMS.txt` obok archiwum. Po skopiowaniu na drugą maszynę sprawdź je:

```bash
sha256sum -c SHA256SUMS.txt
```
