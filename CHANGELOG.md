# Changelog

## 0.12.1 — development release

- Fixed: the password stayed in the clipboard after the promised minute when
  the app was in the background. Android 10+ refuses clipboard reads from
  background apps, so the cleanup read `null`, concluded the clip was not
  ours and skipped the wipe. An unreadable clipboard now counts as ours and is
  cleared; only content visibly different is left alone.

## 0.12.0 — development release

- Copied passwords are marked as sensitive, so Android 13 and newer hide the
  clipboard preview instead of showing the password.
- The clipboard entry is removed automatically about a minute after copying.
  If something else was copied in the meantime, that content is left alone.
- The window uses `FLAG_SECURE`: generated passwords no longer appear in the
  recents thumbnail, screenshots or screen recordings.
- The passphrase field disables suggestions, autocorrection and per-user input
  learning, so the keyboard does not remember typed passwords.
- `PRIVACY.md` describes all four behaviours.

## 0.11.0 — development release

- Releases are now signed with the project key instead of the Android debug
  key, so later versions install as an update over this one. The behaviour of
  the app is unchanged.

## 0.10.3 — development release

- `tools/release_apk.sh` verifies the artifact before publishing: it refuses an
  APK that requests the `INTERNET` permission, rejects a debug signature
  unless `VERBAMIX_ALLOW_DEBUG_SIGNING=1` is set, and no longer overwrites an
  existing build of the same version without `VERBAMIX_FORCE=1`.
- The build info file now records the permissions and the signing certificate.
- CI enforces `dart format` and pins its actions to fixed commits.
- Removed unused theme and entropy code; cards now provide a `Material`
  ancestor, so list tiles inside them get ripples again.

## 0.10.2 — development release

- The language setting has a "System" option, so a manual choice can be
  reverted without resetting the rest of the app.
- With "System" selected, the interface also follows a language change made in
  the system settings while the app is running.

## 0.10.1 — development release

- The interface no longer starts in Polish on every device. Without a saved
  choice the app follows the system language: Polish when the device asks for
  Polish, English for every other language, including unsupported ones.
- Picking a language in Settings still wins over the system language.
- “Restore defaults” now returns to following the system language instead of
  forcing Polish.

## 0.10.0 — development release

- Reworked the manual builder into a free-text passphrase editor: type custom
  words, separators, and capitalization directly. Dictionary words can still be
  inserted from search.
- Added a prominent “Zbuduj hasło” action with a pencil icon on the Words tab.
- The About card now uses only the language-appropriate app name: “Mikser Słów”
  in Polish and “VerbaMix” in English.
- Manual entropy is a conservative estimate based on dictionary words, custom
  word space, and character entropy.

## 0.9.0 — development release

- Added a manual passphrase builder. Tap the pencil action “Zbuduj hasło” on
  the Words tab, type your own words, separators, and capitalization, or insert
  dictionary words. Entropy, crack time, and grapheme count update live.
- The builder accepts custom words; dictionary search ranks exact matches
  first, then prefixes, then substrings, and folds diacritics.

## 0.8.0 — development release

- Removed the optional profanity feature, its settings toggle, dialog, state,
  and bundled `*_profanity.txt` assets.
- Kept the base dictionaries filtered against the internal blocklist; the
  blocklist is only used by tooling and is not bundled into the app.
- Simplified dictionary metadata and removed profanity fields from
  `index.json`.

## 0.7.2 — development release

- The character counter now counts exact extended grapheme clusters instead of
  Unicode code points, including combining marks, flags, and joined emoji.
- Declared `characters` 1.4.1 as a direct dependency; it was already transitive
  through Flutter. License: BSD-3-Clause.

## 0.7.1 — development release

- Fixed dialog action buttons disappearing because the full-width button theme
  forced an infinite minimum width. Screen actions keep their full width.
- Replaced the large About shortcuts with compact one-line text actions.

## 0.7.0 — development release

- Cleaned all eight dictionaries: removed subtitle artifacts, foreign filler,
  names/places, typos, and replaced spellings.
- Added optional profanity lists for Thai, Spanish, German, French, Dutch, and
  Portuguese; the lists exclude hateful slurs.
- Extended the word-list validator with sorting, declared-count, cleanup,
  name/place, profanity, and base/profanity-overlap checks.
- Updated dictionary sizes in metadata, documentation, and licenses.

## 0.6.1 — development release

- Restored the explicit low-entropy warning banner.
- The warning now expands and fades in gently, and the password panel reserves more height.

## 0.6.0 — development release

- Stable password-panel height and low-entropy warning moved into the entropy chip.
- Theme-mode tiles kept on one line.
- Case-mode tiles kept on one line on narrow screens.

## 0.5.1 — development release

- Added name/place and profanity filtering to the German, French, Dutch, and Portuguese word lists.
- Extended the word-list validator with those quality checks.

## 0.5.0 — development release

- Lazy loading: only active dictionaries are loaded at startup; inactive dictionaries load on first enable.
- German, French, Dutch, and Portuguese dictionaries (7,776 words each).
- Case-mode tiles kept on one line, including on narrow devices.

## 0.4.2 — development release

- Settings shows only active dictionaries; inactive dictionaries are collapsed under “Other dictionaries”.

## 0.4.1 — development release

- Removed the digit-count chip from the password panel; only character count remains.

## 0.4.0 — development release

- Password panel now shows character count.
- Digit-mode tiles are kept on one line in the generator and settings.
- Diacritics replacement is enabled by default and is configured only in Settings.
- Dialog actions (Cancel/Save, Cancel/Enable) are kept on one line.
- Password statistics helper and widget tests.

## 0.3.0 — development release

- Spanish dictionary (7,776 words), disabled by default.
- Four bundled dictionaries; up to three active at once.
- Spanish language label and licensing.

## 0.2.0 — development release

- Thai dictionary (7,776 words), disabled by default.
- Maximum of three active dictionaries, configurable in Settings.
- Collapsible separator picker.
- Capital letter position: beginning or end of each word.
- Digit position: beginning or end of the password or each word.
- Polish/English localization fixes for dictionary names.
- Noto Sans Thai fallback font.

## 0.1.0 — development release

- Initial Flutter/Android skeleton.
- Word-password generator with Polish and English dictionaries.
- Polish dictionary expanded to 7,776 words (CC BY-SA 4.0 extended list).
- Optional Polish/English profanity word lists, disabled by default.
- Thai dictionary (7,776 words), disabled by default, with Noto Sans Thai fallback.
- Maximum of three active dictionaries, configured in Settings.
- Collapsible separator picker.
- Capital letter position (beginning or end of each word).
- Digit position (beginning or end of the password or each word).
- Configurable language mix, random interleaving, digits, case, diacritics,
  separators, and custom separators.
- Character-password generator.
- Three-screen shell: words, characters, settings.
- Light/dark/system themes, five palettes, accents, and Material You.
- Polish and English localizations.
- F-Droid-oriented project setup: no internet permission in release, GPL
  license, fastlane metadata, draft F-Droid metadata, privacy and license docs.
- Unit tests for generators and entropy.
