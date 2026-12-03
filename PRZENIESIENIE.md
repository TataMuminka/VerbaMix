# Przeniesienie VerbaMix na inną maszynę

Ten dokument opisuje, co przenosić, czego nie przenosić i jak odtworzyć build
na nowym komputerze. Nowy agent powinien najpierw przeczytać
`DLA_AGENTA.md`.

- Wersja: **0.10.0**
- Build: **18**
- Pakiet: `pl.verbamix.app`
- Data przygotowania pakietu: **2026-11-19**
- Repozytorium: Git, gałąź `main`, commit początkowy z importu 0.10.0+18;
  remote nieustawiony (publikacja wstrzymana)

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

## Repozytorium Git

Po przeniesieniu projektu zainicjalizowano repozytorium Git. Stan na dziś:

- gałąź `main`, commit początkowy
  `chore(repo): initial import of VerbaMix 0.10.0 (build 18)` — 147 plików,
  zawartość archiwum źródłowego,
- tożsamość autora ustawiona tylko lokalnie (`git config --local user.name`,
  `git config --local user.email`),
- brak remote'a; `gh` jest zainstalowany i zalogowany, ale publikacja jest
  wstrzymana do decyzji o GitHub lub GitLab,
- jedno odstępstwo od archiwum: `android/.gitignore` zawiera dodatkową linię
  `/.kotlin` — build Fluttera 3.47.9 z Kotlinem 2.4.0 tworzy ten katalog, a
  archiwum go nie obejmowało.

Archiwum źródłowe zachowuje wartość jako zamrożony punkt startowy wersji
0.10.0+18. Dalsza praca odbywa się na repozytorium; po każdym etapie commit z
opisem w Conventional Commits. `git status` po buildzie ma być czysty — jeśli
pojawiają się nowe artefakty, dopisz je do `.gitignore`.

Gdy zapadnie decyzja o publikacji:

```bash
# GitHub (gh zalogowany, scope repo + workflow);
# repozytorium musi być publiczne — F-Droid buduje ze źródeł
gh repo create <konto>/VerbaMix --public --source=. --remote=origin
git push -u origin main

# GitLab
# utworzyć publiczny projekt w interfejsie GitLab, potem:
git remote add origin git@gitlab.com:<konto>/verbamix.git
git push -u origin main
```

Nie zakładaj remote'a ani nie pushuj bez zgody użytkownika. Po publikacji
uzupełnij `SourceCode`, `IssueTracker` i `WebSite` w
`fdroiddata/pl.verbamix.app.yml` — obecne adresy są przykładowe.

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
- Projekt ma repozytorium Git (szczegóły w sekcji „Repozytorium Git”); remote
  nie jest ustawiony, więc klonowanie na kolejnej maszynie wymaga wcześniejszej
  publikacji albo ponownego przeniesienia archiwum.
- Kolejne buildy release z różnych maszyn mają inny klucz debugowy, dlatego
  aktualizacja „w miejscu” kończy się błędem `INSTALL_FAILED_UPDATE_INCOMPATIBLE`
  (sprawdzone). Przed wydaniem publicznym potrzebny jest keystore release
  trzymany poza repozytorium.

## Publikacja w F-Droid

Polityka włączenia do głównego repozytorium F-Droid (sekcja „Quality Control”,
punkt 6) wymaga, aby aplikacja była aktywnie rozwijana przez co najmniej
3 miesiące **publicznie** („in public”). Wyjątki: potwierdzeni użytkownicy,
autor utrzymuje już inne aplikacje w F-Droid, aplikacja powstała na wydarzenie.

Z tego wynika kolejność działań: najpierw publiczne repozytorium, potem
3 miesiące widocznego rozwoju, na końcu zgłoszenie. Okres liczy się od
publicznej historii, nie od pierwszego lokalnego commita — obecna historia
lokalna zegara nie uruchamia.

Zgłoszenie polega na merge requeście do repozytorium `fdroiddata` z plikiem
`metadata/pl.verbamix.app.yml`. Lokalny `fdroiddata/pl.verbamix.app.yml` jest
gotowym szablonem, ale wymaga uzupełnienia adresów.

Stan: **wstrzymane** — brak remote'a Git, brak keystore release, otwarta
decyzja GitHub kontra GitLab. Do czasu przyjęcia aplikację można udostępniać
jako APK lub z własnego repozytorium F-Droid.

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
