# Privacy policy / Polityka prywatności

## English

VerbaMix / Mikser Słów is an offline password generator.

- It does **not** collect, transmit, sell, or share personal data.
- The release build has **no `INTERNET` permission**.
- There are no accounts, analytics, crash reporting, advertising SDKs, push
  notifications, or cloud services.
- Generated passwords exist only in the app's memory and in the system
  clipboard when the user explicitly taps “Copy”.
- The clipboard entry is marked sensitive, so Android 13 and newer hide its
  preview, and it is removed automatically about a minute after copying.
  Android does not let a background app read the clipboard, so when the
  minute passes while VerbaMix is in the background the clipboard is cleared
  without checking what it holds: content copied in another app in the
  meantime can be cleared as well.
- The generated password is kept out of the recents thumbnail, screenshots and
  screen recordings; the system window uses `FLAG_SECURE`.
- The passphrase field disables keyboard suggestions, autocorrection and
  per-user input learning, so an input method does not store what you type.
- Settings are stored locally with Android `SharedPreferences`.
- The app does not request access to contacts, location, camera, microphone,
  files, or other sensitive data.

Because the app does not collect data, there is no data controller to contact
for access or deletion requests. The source code is public so the claims above
can be verified.

## Polski

VerbaMix / Mikser Słów to offline'owy generator haseł.

- Aplikacja **nie zbiera, nie wysyła, nie sprzedaje i nie udostępnia** danych
  osobowych.
- Wersja release **nie ma uprawnienia `INTERNET`**.
- Nie ma kont, analityki, raportowania awarii, reklam, powiadomień push ani
  usług chmurowych.
- Wygenerowane hasła istnieją tylko w pamięci aplikacji oraz w schowku systemowym,
  gdy użytkownik świadomie naciśnie „Kopiuj”.
- Wpis w schowku jest oznaczony jako wrażliwy, więc Android 13 i nowszy nie
  pokazuje jego podglądu, a po około minucie jest usuwany automatycznie.
  Android nie pozwala aplikacji w tle odczytać schowka, więc gdy minuta mija,
  a VerbaMix jest w tle, schowek jest czyszczony bez sprawdzania jego
  zawartości: zawartość skopiowana w międzyczasie w innej aplikacji też może
  zostać usunięta.
- Wygenerowane hasło nie trafia do miniatury w „Ostatnich”, zrzutów ekranu ani
  nagrań ekranu — okno systemowe używa `FLAG_SECURE`.
- Pole własnego hasła ma wyłączone podpowiedzi klawiatury, autokorektę i uczenie
  się wpisywanego tekstu, więc klawiatura nie zapamiętuje tego, co wpisujesz.
- Ustawienia są przechowywane lokalnie w Android `SharedPreferences`.
- Aplikacja nie prosi o dostęp do kontaktów, lokalizacji, aparatu, mikrofonu,
  plików ani innych wrażliwych danych.

Ponieważ aplikacja nie zbiera danych, nie ma administratora danych, do którego
można kierować wniosków o dostęp lub usunięcie. Kod źródłowy jest publiczny,
więc powyższe deklaracje można zweryfikować.
