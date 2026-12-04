# VerbaMix / Mikser Słów

**VerbaMix** (Polish UI: **Mikser Słów**) is an offline, privacy-first
password generator for Android. It mixes words from multiple dictionaries into
passwords that are easy to remember, and it also includes a classic
character-based password generator.

The project is a clean-room implementation inspired by the idea of memorable
word passwords. It does not reuse the name, code, graphics, dictionary, or
visual identity of any existing password generator.

## Status

Early development (`0.10.x`). The core generator, the three main tabs, the
manual passphrase editor, the theme system, Polish/English UI, and the
F-Droid-oriented project skeleton are in place.

- Android package: `pl.verbamix.app`
- License: `GPL-3.0-or-later`
- Release build: **no `INTERNET` permission**, no ads, no analytics
- Designed for F-Droid and reproducible builds

## Features

### Word passwords

- Eight dictionaries bundled offline: Polish (7,711), English (7,772), Thai (7,774), Spanish (7,657), German (7,620), French (7,641), Dutch (7,670), and Portuguese (7,675).
- Configurable mix, for example `3 Polish + 1 English`; up to three dictionaries can be active at once.
- Polish and English are active by default; the other six are available in Settings and disabled by default. Settings shows active dictionaries first and keeps inactive ones under a collapsible “Other dictionaries” section.
- Only active dictionaries are loaded at startup; inactive dictionaries are loaded on first enable.
- Optional random interleaving of languages.
- Digits: none, one digit, or one per word; digit position can be at the beginning or end.
- Lowercase, capitalized (at the beginning or end of each word), or uppercase words.
- Replacement of Polish diacritics (`ą → a`, `ć → c`, …), enabled by default and configured only in Settings.
- A collapsible separator picker with a large set of separators plus a custom separator.
- Bundled word lists are filtered for common profanity and hateful slurs; there is no profanity option.
- Thai dictionary support with a bundled Noto Sans Thai fallback font.
- Manual passphrase builder: tap the pencil action “Zbuduj hasło” on the Words
  tab, type your own words, separators, and capitalization, or insert words
  from active dictionaries. Estimated entropy, crack time, and grapheme count
  update live.
- Exact grapheme-cluster count, transparent entropy, and crack-time estimate.

The UI is future-proof for more dictionaries: add a word-list asset and an entry
in `assets/wordlists/index.json` (code, translation key, asset path, default
count, diacritics flag). The word screen and settings screen render the
dictionary list dynamically. The current bundle contains Polish, English, Thai, Spanish, German, French, Dutch, and Portuguese; up to three can be active at once.

### Character passwords

- Length 8–64.
- Lowercase, uppercase, digits, and symbols.
- Optional exclusion of ambiguous characters (`0/O`, `1/l/I`, `|`).
- Entropy based on the actual selected character pool.

### Appearance and settings

- Light, dark, and system themes.
- Five color palettes: Carbonfox, Rose Pine, Lucent Orng, Ayu, and Material.
- Five accent colors.
- Material You support on Android 12+.
- Polish and English interface.
- Generator defaults and reset-to-defaults.
- About screen with licenses and privacy information.

## Privacy

The release build has **no `INTERNET` permission**. There is no analytics,
crash reporting, advertising, account system, or cloud sync. Every password is
generated locally with a cryptographically secure random source.

See [PRIVACY.md](PRIVACY.md).

## Build

Requirements: Flutter 3.47+ / Dart 3.13+, Android SDK, Java 17+.

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

The release APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

For a sideloadable installer, `tools/release_apk.sh` builds one **universal**
APK and writes it to `~/Pobrane/VerbaMix-<version>-build<build>-universal.apk`.
The output directories can be overridden with `VERBAMIX_OUT` and
`VERBAMIX_ARCHIVE`.

### Release signing

Without signing setup, a release build is signed with the Android debug key
and Gradle prints a warning saying so. That is fine for local testing, but the
packaging script refuses such an APK unless `VERBAMIX_ALLOW_DEBUG_SIGNING=1`
is set, because a debug key cannot be used for updates anyone can install.

To sign a real release, create a keystore outside the repository and describe
it in `android/key.properties`:

```properties
storeFile=/absolute/path/to/verbamix-release.jks
storePassword=<store password>
keyAlias=verbamix
keyPassword=<key password>
```

`android/key.properties` and any `*.jks`/`*.keystore` file are ignored by git.
Keep the keystore backed up: losing it means no existing installation can be
updated any more. F-Droid builds and signs the app with its own key, so the
keystore matters only for our own APK channel.

For F-Droid, the build must be produced from a tagged public source tree. The
draft metadata is in [`fdroiddata/pl.verbamix.app.yml`](fdroiddata/pl.verbamix.app.yml).
The final metadata belongs in the `fdroiddata` repository as
`metadata/pl.verbamix.app.yml`.

## Word lists and licenses

- `assets/wordlists/pl.txt` — 7,711 Polish words. The original 2,287-word
  core is **CC0 1.0**; the extended frequency-based selection is
  **CC BY-SA 4.0** (FrequencyWords / OpenSubtitles2018 attribution). It
  contains no personal data and no profanity.
- `assets/wordlists/en.txt` — 7,772 words derived from the **EFF Large Wordlist**
  for passphrases, licensed under **CC BY 3.0 US**. Dice numbers were removed and
  duplicates were dropped. See `assets/wordlists/LICENSE-en.txt`.
- `assets/wordlists/th.txt` — 7,774 Thai words selected from PyThaiNLP /
  Thai National Corpus frequency data, **CC0 1.0**. Thai is disabled by default.
  See `assets/wordlists/LICENSE-th.txt`.
- `assets/wordlists/es.txt` — 7,657 Spanish words selected from
  FrequencyWords / OpenSubtitles2018, **CC BY-SA 4.0**. Spanish is disabled by
  default. See `assets/wordlists/LICENSE-es.txt`.
- `assets/wordlists/{de,fr,nl,pt}.txt` — 7,620 German, 7,641 French, 7,670
  Dutch, and 7,675 Portuguese words, selected from FrequencyWords /
  OpenSubtitles2018,
  **CC BY-SA 4.0**. See `assets/wordlists/LICENSE-de.txt`, etc.
- **Nunito** font — SIL Open Font License 1.1. See `assets/fonts/OFL.txt`.
- **Noto Sans Thai** fallback font — SIL Open Font License 1.1. See `assets/fonts/OFL-NotoSansThai.txt`.
- Material icons — Apache License 2.0, via Flutter.

- The word-list validator checks every dictionary for duplicates, ordering,
  malformed entries, name/place leakage, and blocked profanity. It also checks
  declared counts and the curated cleanup lists.

  The full attribution list is in [LICENSES.md](LICENSES.md).

## Project layout

```
lib/
  app/            app shell, state, theme, native bridge
  features/       words, characters, settings, home
  shared/         reusable widgets and generators
assets/
  fonts/          Nunito + OFL
  translations/   pl.json, en.json
  wordlists/      pl.txt, en.txt + license notices
fastlane/         F-Droid / Play-compatible metadata
fdroiddata/       draft F-Droid build metadata
```

## F-Droid notes

- No proprietary dependencies, Google Play Services, Firebase, ads, or tracking.
- No `INTERNET` permission in the release manifest.
- All dependencies are FLOSS and resolvable from trusted Maven repositories.
- The app does not self-update; F-Droid handles updates.
- The app ID is stable: `pl.verbamix.app`.
- The app is independent and does not use the „Hasłomat” name, logo, code, or
  dictionary.

## Roadmap

- More bundled dictionaries and a dictionary manager.
- F-Droid inclusion after the project has a public release history.
- Optional encrypted backup/export of settings.
- Autofill service (treated as a password-manager feature; security review first).
- Reproducible-build verification and an F-Droid metadata merge request.

## Disclaimer

This is not legal advice. Before publishing under the VerbaMix name, complete a
proper trademark clearance in the relevant classes and jurisdictions.
