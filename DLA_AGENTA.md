# DLA AGENTA — start tutaj

Ten plik jest przeznaczony dla nowego agenta, który otwiera projekt na innej
maszynie. Przeczytaj go przed pierwszym uruchomieniem czegokolwiek.

## Kolejność czytania

1. `DLA_AGENTA.md` — ten plik,
2. `AGENTS.md` — zasady pracy w projekcie,
3. `PRZENIESIENIE.md` — procedura przeniesienia i wymagania,
4. `README.md` — architektura, funkcje i build,
5. `CHANGELOG.md` — aktualny stan wersji.

## Stan projektu

- Nazwa: **VerbaMix** / **Mikser Słów**
- Pakiet: `pl.verbamix.app`
- Wersja: **0.10.0**
- Build: **18**
- Aplikacja Android we Flutterze, offline, bez `INTERNET` w release.
- Brak publicznego wydania; F-Droid niezgłoszone.
- Release jest podpisany kluczem debugowym.
- Projekt nie ma historii Git — archiwum jest źródłem prawdy.

## Pierwsze 10 minut

Uruchom w katalogu projektu:

```bash
pwd
ls
flutter --version
dart --version
java -version
python3 --version
echo "${ANDROID_HOME:-}"
adb version
```

Oczekiwane:

- Flutter **3.47.9** stable,
- Dart **3.13.7**,
- JDK **17**,
- Python **3.x**,
- Android SDK ustawiony przez `ANDROID_HOME` lub `ANDROID_SDK_ROOT`,
- `adb` dostępny w `PATH`.

Jeśli czegoś brakuje, przejdź do sekcji „Narzędzia”.

## Narzędzia — dociągnięcie i konfiguracja

**Najpierw zapytaj użytkownika o zgodę na pobranie/instalację.** Nie uruchamiaj
`curl | sh`, nie instaluj globalnie bez potwierdzenia i nie kopiuj
`android/local.properties` ze starej maszyny.

### Flutter 3.47.9

- Oficjalne instrukcje: https://docs.flutter.dev/get-started/install/linux
- Alternatywa z oficjalnego repozytorium:

```bash
git clone --depth 1 --branch 3.47.9 \
  https://github.com/flutter/flutter.git "$HOME/opt/flutter"
export PATH="$HOME/opt/flutter/bin:$PATH"
flutter doctor
```

Po instalacji sprawdź, czy `flutter --version` pokazuje wersję 3.47.9.

### JDK 17

Na Debian/MX Linux:

```bash
sudo apt update
sudo apt install openjdk-17-jdk
```

Na Fedora:

```bash
sudo dnf install java-17-openjdk-devel
```

Sprawdź:

```bash
java -version
```

### Android SDK

- Oficjalne Android Studio: https://developer.android.com/studio
- Command-line tools: https://developer.android.com/studio#command-line-tools-only

Po instalacji ustaw zmienne, np.:

```bash
export ANDROID_HOME="$HOME/opt/android-sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
```

Zainstaluj platformę i narzędzia zgodne z Flutterem 3.47.9, m.in.:

```bash
sdkmanager "platform-tools" "platforms;android-36" "build-tools;36.0.0"
flutter doctor --android-licenses
flutter config --android-sdk "$ANDROID_HOME"
export PATH="$ANDROID_HOME/build-tools/36.0.0:$PATH"
flutter doctor -v
```

Jeśli `build-tools;36.0.0` nie jest dostępne w Twoim kanale SDK, użyj wersji
build-tools wymaganej przez `flutter doctor` i zainstalowaną platformę.

### Python 3

Na Debian/MX Linux:

```bash
sudo apt install python3
```

Na Fedora:

```bash
sudo dnf install python3
```

Sprawdź:

```bash
python3 --version
```

### Git, tar, unzip, adb

```bash
# Debian/MX Linux
sudo apt install git tar unzip android-tools-adb

# Fedora
sudo dnf install git tar unzip android-tools
```

`adb` może też pochodzić z Android SDK (`platform-tools`).

## Pierwsze uruchomienie projektu

`flutter pub get` pobiera paczki z pub.dev. Jeśli nie ma ich w cache,
zapytaj użytkownika o zgodę na dostęp do sieci.

```bash
flutter pub get
flutter analyze
flutter test
python3 tools/check_wordlists.py
dart format --output=none --set-exit-if-changed lib test
```

Oczekiwane dla wersji 0.10.0+18:

- `flutter analyze` — `No issues found!`
- `flutter test` — **39 testów**, wszystkie przechodzą,
- `python3 tools/check_wordlists.py` — `All word lists are valid.`
- formatowanie — `0 changed`.

Nie uruchamiaj `flutter pub upgrade` bez zgody — `pubspec.lock` jest częścią
projektu.

## Build

Debug:

```bash
flutter build apk --debug
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

Release/uniwersalny:

```bash
./tools/release_apk.sh
```

Domyślnie skrypt zapisuje APK w `~/Pobrane`, a informacje w
`~/Projekty/VerbaMix-APK`. Na nowej maszynie użyj zmiennych:

```bash
VERBAMIX_OUT="$HOME/Downloads" \
VERBAMIX_ARCHIVE="$HOME/VerbaMix-builds" \
./tools/release_apk.sh
```

Przed publikacją sprawdź, że release nie ma `INTERNET`:

```bash
aapt dump badging build/app/outputs/flutter-apk/app-release.apk | head -3
unzip -l build/app/outputs/flutter-apk/app-release.apk | grep -i profanity || true
```

## Zasady, których nie wolno pominąć

- Nie zmieniaj kodu poza zakresem zlecenia.
- Nie dodawaj zależności bez uzasadnienia i zgody.
- Nie usuwaj, nie przenoś i nie nadpisuj plików bez zgody użytkownika.
- Nie czytaj sekretów, `.env`, kluczy, schowka ani danych osobowych.
- Nie commituj, nie pushuj i nie twórz PR bez zgody.
- Nie pobieraj i nie uruchamiaj kodu z sieci bez wcześniejszego sprawdzenia
  źródła i zgody użytkownika.
- Przed operacjami destrukcyjnymi użyj `./.trash/` lub zapytaj.

## Znane ograniczenia

- Release APK jest podpisany debugowym kluczem.
- F-Droid niezgłoszone; adresy w `fdroiddata/` są przykładowe.
- Brak hindi, chińskiego i japońskiego.
- Słowniki są gotowe w `assets/wordlists/`; do ich ponownej generacji potrzebne
  są zewnętrzne dane FrequencyWords, których nie ma w archiwum.
- Brak historii Git — po przeniesieniu warto założyć repozytorium.

## Kryteria ukończenia po przejęciu

1. `flutter doctor` nie pokazuje błędów blokujących build Android.
2. `flutter pub get` kończy się sukcesem.
3. `flutter analyze` — brak problemów.
4. `flutter test` — 39/39.
5. `python3 tools/check_wordlists.py` — wszystkie listy poprawne.
6. `flutter build apk --debug` — sukces.
7. Release buduje się przez `tools/release_apk.sh`.
8. Wiadomo, że APK release jest debug-signed i nie ma `INTERNET`.
