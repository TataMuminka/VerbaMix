import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../features/home/home_shell.dart';
import 'app_state.dart';
import 'theme.dart';

class VerbaMixApp extends StatelessWidget {
  const VerbaMixApp({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final localization = EasyLocalization.of(context);
    return AppStateScope(
      state: appState,
      child: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          return MaterialApp(
            title: 'app_name'.tr(),
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(
              option: appState.themeOption,
              materialYou: appState.materialYouEnabled
                  ? appState.materialYouColors
                  : null,
            ),
            darkTheme: AppTheme.dark(
              option: appState.themeOption,
              materialYou: appState.materialYouEnabled
                  ? appState.materialYouColors
                  : null,
            ),
            themeMode: appState.themeMode,
            locale: appState.locale,
            supportedLocales:
                localization?.supportedLocales ??
                const [Locale('pl'), Locale('en')],
            localizationsDelegates: localization?.delegates ?? const [],
            home: const HomeShell(),
          );
        },
      ),
    );
  }
}
