# AGENTS.md — zasady pracy nad VerbaMix / Mikser Słów

> Nowa maszyna lub nowy agent: najpierw przeczytaj `DLA_AGENTA.md`, a następnie
> `PRZENIESIENIE.md`.

Ten plik jest wiążący dla każdej zmiany w projekcie. Ma pierwszeństwo przed
domyślnymi nawykami agenta. Przy konflikcie: najpierw zakres zlecenia, potem
ten plik, potem istniejące konwencje kodu.

## Kontekst projektu

- Aplikacja Android we Flutterze, pakiet `pl.verbamix.app`.
- Nazwa: **VerbaMix / Mikser Słów**.
- Tryb offline: release nie ma uprawnienia `INTERNET`, analityki, reklam ani
  trackerów.
- Docelowo F-Droid; kod GPL-3.0-or-later, słowniki i fonty z jasnymi licencjami.
- Stan obecny: development, bez publicznego wydania.
- Wydania testowe: `tools/release_apk.sh`, numer builda z `pubspec.yaml`.

## Zasady przy każdej zmianie

1. **Tylko zakres zlecenia.** Nie refaktoryzuj, nie zmieniaj nazw, nie
   „przy okazji” nie poprawiaj kodu poza opisanym zakresem.
2. **Testy i lintery.** Po zmianie uruchom:
   - `flutter analyze`
   - `flutter test`
   - `python3 tools/check_wordlists.py` (jeśli zmieniasz słowniki lub
     `index.json`)
   - `dart format --output=none --set-exit-if-changed lib test` (kontrola
     formatowania)
3. **Testy dla zmian.** Każda zmieniona funkcja/logika musi mieć test
   jednostkowy albo widgetowy. Jeśli testu nie da się sensownie dodać, opisz
   dlaczego w raporcie.
4. **Bez nowych zależności bez uzasadnienia.** Podaj nazwę, wersję, licencję
   i powód. Preferuj rozwiązania bez nowych paczek.
5. **Czystość.** Usuń pliki tymczasowe, zakomentowany kod, nieużywane importy
   i martwe funkcje. Nie zostawiaj śmieci w repo.
6. **Bez sekretów.** Nie dodawaj kluczy, tokenów, haseł, keystore’ów ani
   danych osobowych. Release keystore nie należy do repo.
7. **Bez zmiany zachowania poza zakresem.** Jeśli widzisz problem poza
   zakresem, opisz go w raporcie; nie naprawiaj bez zgody.

## Obowiązkowy raport po zmianie

Po każdej zmianie odpowiedz dokładnie na te punkty:

- **Zmienione pliki i dlaczego.**
- **Założenia.** Które założenia przyjąłeś i które nie zostały potwierdzone
  w kodzie lub wymaganiach.
- **Bezpieczeństwo.** Czy zmiana wpływa na bezpieczeństwo, uwierzytelnianie,
  dane osobowe lub zależności?
- **Niepewność.** Który fragment nie jest w pełni pewny?
- **Scenariusze brzegowe.** Co sprawdzono: puste dane, błędy, duże wartości,
  brak uprawnień, nieobsługiwane locale itp.
- **Ograniczenia i późniejsze zadania.** Co zostaje na później?
- **Wyniki testów i linterów dosłownie:** liczba testów, błędy, ostrzeżenia.

## Co trzecią zmianę lub na koniec etapu

Dodatkowo:

1. Sprawdź spójność z architekturą i konwencjami z tego pliku.
2. Wyszukaj sekrety i klucze w zmienionych plikach oraz w konfiguracji.
3. Wskaż miejsca, w których walidacja danych wejściowych jest niepełna.
4. Zaproponuj optymalizacje, ale **nie wdrażaj ich bez zgody**.

## Architektura i konwencje

- Stan aplikacji: `lib/app/app_state.dart`, `ChangeNotifier` +
  `AppStateScope` (InheritedNotifier). Nie dodawaj nowego state managera bez
  zgody.
- Motyw: `lib/app/theme.dart`; pięć palet, akcenty, Material You.
- Generatory: czyste funkcje w `lib/shared/utils/password_generator.dart`.
  Losowość: `Random.secure()`.
- Słowniki: `assets/wordlists/index.json` + pliki `.txt`. Nowy język dodaje
  wpis w JSON, plik słownika, tłumaczenie `wordlist_<code>` i test/licencję.
- Maksymalnie **3 aktywne słowniki**; domyślnie PL + EN.
- Tajski i hiszpański są domyślnie wyłączone.
- Profanity: osobne listy PL/EN, domyślnie wyłączone, tylko po potwierdzeniu.
- Lokalizacja: `easy_localization`, pliki `assets/translations/{pl,en}.json`.
- Testy: `test/`; generator testowany na deterministycznym `Random(seed)`.
- Wydania: `tools/release_apk.sh`; nazwa pliku zawiera wersję i build.
- F-Droid: brak proprietary deps, brak `INTERNET` w release, źródła i
  licencje w repo.

## Znane ograniczenia

- Release APK jest obecnie podpisany debugowym kluczem.
- F-Droid nie zostało jeszcze zgłoszone.
- Słowniki PL/ES są oparte na danych częstotliwościowych i mogą wymagać
  dalszego ręcznego czyszczenia jakościowego.
- Thai i Spanish nie mają jeszcze opcjonalnych list przekleństw.
- Brak sejfu haseł, autofill i synchronizacji — to osobny, większy etap.
