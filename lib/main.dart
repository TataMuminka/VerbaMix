import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  _registerLicenses();

  final prefs = await SharedPreferences.getInstance();
  final appState = await AppState.create(prefs);

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('pl'), Locale('en')],
      path: 'assets/translations',
      fallbackLocale: const Locale('pl'),
      startLocale: appState.locale,
      child: VerbaMixApp(appState: appState),
    ),
  );
}

void _registerLicenses() {
  LicenseRegistry.addLicense(() async* {
    final nunito = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Nunito'], nunito);

    final notoThai = await rootBundle.loadString(
      'assets/fonts/OFL-NotoSansThai.txt',
    );
    yield LicenseEntryWithLineBreaks(['Noto Sans Thai'], notoThai);

    final polish = await rootBundle.loadString(
      'assets/wordlists/LICENSE-pl.txt',
    );
    yield LicenseEntryWithLineBreaks(['Polish word list'], polish);

    final english = await rootBundle.loadString(
      'assets/wordlists/LICENSE-en.txt',
    );
    yield LicenseEntryWithLineBreaks(['EFF Large Wordlist'], english);

    final thai = await rootBundle.loadString('assets/wordlists/LICENSE-th.txt');
    yield LicenseEntryWithLineBreaks(['Thai word list'], thai);

    final spanish = await rootBundle.loadString(
      'assets/wordlists/LICENSE-es.txt',
    );
    yield LicenseEntryWithLineBreaks(['Spanish word list'], spanish);

    final german = await rootBundle.loadString(
      'assets/wordlists/LICENSE-de.txt',
    );
    yield LicenseEntryWithLineBreaks(['German word list'], german);

    final french = await rootBundle.loadString(
      'assets/wordlists/LICENSE-fr.txt',
    );
    yield LicenseEntryWithLineBreaks(['French word list'], french);

    final dutch = await rootBundle.loadString(
      'assets/wordlists/LICENSE-nl.txt',
    );
    yield LicenseEntryWithLineBreaks(['Dutch word list'], dutch);

    final portuguese = await rootBundle.loadString(
      'assets/wordlists/LICENSE-pt.txt',
    );
    yield LicenseEntryWithLineBreaks(['Portuguese word list'], portuguese);
  });
}
