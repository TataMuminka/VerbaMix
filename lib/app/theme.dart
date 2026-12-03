import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_color_utilities/material_color_utilities.dart' as mcu;

class AppColors {
  AppColors._();

  static const primary = Color(0xFF0049CC);
  static const primaryLight = Color(0xFF6B8AFD);
  static const accent = Color(0xFFFFB74D);
  static const success = Color(0xFF4ADE80);
  static const warning = Color(0xFFFF9F43);
  static const danger = Color(0xFFFF6B6B);
  static const darkBackground = Color(0xFF070B14);
  static const darkSurface = Color(0xFF101827);
  static const darkSurfaceHigh = Color(0xFF182235);
  static const lightBackground = Color(0xFFF5F7FB);
  static const lightSurface = Color(0xFFFFFFFF);
}

/// The five tonal palettes Android derives from the wallpaper on Android 12+.
/// Each palette contains the 13 tones exposed by `android.R.color.system_*`
/// (100, 90, ... 10, 5, 1, 0), matching the palette that the system uses for
/// its own Material You surfaces and accents.
class MaterialYouColors {
  MaterialYouColors(this.palette)
    : _primary = mcu.TonalPalette.fromList(palette.sublist(0, 13)),
      _secondary = mcu.TonalPalette.fromList(palette.sublist(13, 26)),
      _tertiary = mcu.TonalPalette.fromList(palette.sublist(26, 39)),
      _neutral = mcu.TonalPalette.fromList(palette.sublist(39, 52)),
      _neutralVariant = mcu.TonalPalette.fromList(palette.sublist(52, 65));

  final List<int> palette;
  final mcu.TonalPalette _primary;
  final mcu.TonalPalette _secondary;
  final mcu.TonalPalette _tertiary;
  final mcu.TonalPalette _neutral;
  final mcu.TonalPalette _neutralVariant;
  final mcu.TonalPalette _error = mcu.TonalPalette.of(25, 84);

  late final ColorScheme light = _buildScheme(Brightness.light);
  late final ColorScheme dark = _buildScheme(Brightness.dark);

  ColorScheme schemeFor(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  Color get primary => light.primary;
  Color get secondary => light.secondary;
  Color get tertiary => light.tertiary;

  ColorScheme _buildScheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final base = ColorScheme.fromSeed(
      seedColor: Color(_primary.get(isDark ? 80 : 40)),
      brightness: brightness,
    );
    int tone(mcu.TonalPalette palette, int lightTone, int darkTone) =>
        palette.get(isDark ? darkTone : lightTone);
    return base.copyWith(
      primary: Color(tone(_primary, 40, 80)),
      onPrimary: Color(tone(_primary, 100, 20)),
      primaryContainer: Color(tone(_primary, 90, 30)),
      onPrimaryContainer: Color(tone(_primary, 10, 90)),
      secondary: Color(tone(_secondary, 40, 80)),
      onSecondary: Color(tone(_secondary, 100, 20)),
      secondaryContainer: Color(tone(_secondary, 90, 30)),
      onSecondaryContainer: Color(tone(_secondary, 10, 90)),
      tertiary: Color(tone(_tertiary, 40, 80)),
      onTertiary: Color(tone(_tertiary, 100, 20)),
      tertiaryContainer: Color(tone(_tertiary, 90, 30)),
      onTertiaryContainer: Color(tone(_tertiary, 10, 90)),
      error: Color(tone(_error, 40, 80)),
      onError: Color(tone(_error, 100, 20)),
      errorContainer: Color(tone(_error, 90, 30)),
      onErrorContainer: Color(tone(_error, 10, 90)),
      surface: Color(tone(_neutral, 99, 10)),
      onSurface: Color(tone(_neutral, 10, 90)),
      surfaceDim: Color(tone(_neutral, 87, 6)),
      surfaceBright: Color(tone(_neutral, 98, 24)),
      surfaceContainerLowest: Color(tone(_neutral, 100, 4)),
      surfaceContainerLow: Color(tone(_neutral, 96, 10)),
      surfaceContainer: Color(tone(_neutral, 94, 12)),
      surfaceContainerHigh: Color(tone(_neutral, 92, 17)),
      surfaceContainerHighest: Color(tone(_neutral, 90, 22)),
      onSurfaceVariant: Color(tone(_neutralVariant, 30, 80)),
      outline: Color(tone(_neutralVariant, 50, 60)),
      outlineVariant: Color(tone(_neutralVariant, 80, 30)),
      inverseSurface: Color(tone(_neutral, 20, 90)),
      onInverseSurface: Color(tone(_neutral, 95, 20)),
      inversePrimary: Color(tone(_primary, 80, 40)),
      shadow: Color(tone(_neutral, 0, 0)),
      scrim: Color(tone(_neutral, 0, 0)),
      surfaceTint: Color(tone(_primary, 40, 80)),
    );
  }
}

class ThemePalette {
  const ThemePalette({
    required this.neutral,
    required this.ink,
    required this.primary,
    required this.accent,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
  });

  final Color neutral;
  final Color ink;
  final Color primary;
  final Color accent;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;
}

/// A full palette copied from the OpenCode desktop themes. The neutral colour
/// is the base background and ink is the primary text colour.
class AppThemeOption {
  const AppThemeOption({
    required this.key,
    required this.name,
    required this.light,
    required this.dark,
    this.lightBackground,
    this.darkBackground,
  });

  final String key;
  final String name;
  final ThemePalette light;
  final ThemePalette dark;
  final Color? lightBackground;
  final Color? darkBackground;

  Color backgroundFor(Brightness brightness) => brightness == Brightness.dark
      ? (darkBackground ?? dark.neutral)
      : (lightBackground ?? light.neutral);
}

class AppThemes {
  AppThemes._();

  static const carbonfox = AppThemeOption(
    key: 'carbonfox',
    name: 'Carbonfox',
    lightBackground: Color(0xFFF4F4F4),
    light: ThemePalette(
      neutral: Color(0xFF8E8E8E),
      ink: Color(0xFF161616),
      primary: Color(0xFF0072C3),
      accent: Color(0xFFDA1E28),
      success: Color(0xFF198038),
      warning: Color(0xFFF1C21B),
      error: Color(0xFFDA1E28),
      info: Color(0xFF0043CE),
    ),
    dark: ThemePalette(
      neutral: Color(0xFF393939),
      ink: Color(0xFFF2F4F8),
      primary: Color(0xFF33B1FF),
      accent: Color(0xFFFF8389),
      success: Color(0xFF42BE65),
      warning: Color(0xFFF1C21B),
      error: Color(0xFFFF8389),
      info: Color(0xFF78A9FF),
    ),
  );

  static const rosePine = AppThemeOption(
    key: 'rosepine',
    name: 'Rose Pine',
    light: ThemePalette(
      neutral: Color(0xFFFAF4ED),
      ink: Color(0xFF575279),
      primary: Color(0xFF31748F),
      accent: Color(0xFFD7827E),
      success: Color(0xFF286983),
      warning: Color(0xFFEA9D34),
      error: Color(0xFFB4637A),
      info: Color(0xFF56949F),
    ),
    dark: ThemePalette(
      neutral: Color(0xFF191724),
      ink: Color(0xFFE0DEF4),
      primary: Color(0xFF9CCFD8),
      accent: Color(0xFFEBBCBA),
      success: Color(0xFF31748F),
      warning: Color(0xFFF6C177),
      error: Color(0xFFEB6F92),
      info: Color(0xFF9CCFD8),
    ),
  );

  static const lucentOrng = AppThemeOption(
    key: 'lucent-orng',
    name: 'Lucent Orng',
    light: ThemePalette(
      neutral: Color(0xFFFFF5F0),
      ink: Color(0xFF1A1A1A),
      primary: Color(0xFFEC5B2B),
      accent: Color(0xFFC94D24),
      success: Color(0xFF0062D1),
      warning: Color(0xFFEC5B2B),
      error: Color(0xFFD1383D),
      info: Color(0xFF318795),
    ),
    dark: ThemePalette(
      neutral: Color(0xFF2A1A15),
      ink: Color(0xFFEEEEEE),
      primary: Color(0xFFEC5B2B),
      accent: Color(0xFFFFF7F1),
      success: Color(0xFF6BA1E6),
      warning: Color(0xFFEC5B2B),
      error: Color(0xFFE06C75),
      info: Color(0xFF56B6C2),
    ),
  );

  static const ayu = AppThemeOption(
    key: 'ayu',
    name: 'Ayu',
    light: ThemePalette(
      neutral: Color(0xFFFDFAF4),
      ink: Color(0xFF4F5964),
      primary: Color(0xFF4AA8C8),
      accent: Color(0xFFEF7D71),
      success: Color(0xFF5FB978),
      warning: Color(0xFFEA9F41),
      error: Color(0xFFE6656A),
      info: Color(0xFF2F9BCE),
    ),
    dark: ThemePalette(
      neutral: Color(0xFF0F1419),
      ink: Color(0xFFD6DAE0),
      primary: Color(0xFF3FB7E3),
      accent: Color(0xFFF2856F),
      success: Color(0xFF78D05C),
      warning: Color(0xFFE4A75C),
      error: Color(0xFFF58572),
      info: Color(0xFF66C6F1),
    ),
  );

  static const material = AppThemeOption(
    key: 'material',
    name: 'Material',
    light: ThemePalette(
      neutral: Color(0xFFFAFAFA),
      ink: Color(0xFF263238),
      primary: Color(0xFF6182B8),
      accent: Color(0xFF39ADB5),
      success: Color(0xFF91B859),
      warning: Color(0xFFFFB300),
      error: Color(0xFFE53935),
      info: Color(0xFFF4511E),
    ),
    dark: ThemePalette(
      neutral: Color(0xFF263238),
      ink: Color(0xFFEEFFFF),
      primary: Color(0xFF82AAFF),
      accent: Color(0xFF89DDFF),
      success: Color(0xFFC3E88D),
      warning: Color(0xFFFFCB6B),
      error: Color(0xFFF07178),
      info: Color(0xFFFFCB6B),
    ),
  );

  static const all = <AppThemeOption>[
    carbonfox,
    rosePine,
    lucentOrng,
    ayu,
    material,
  ];

  static AppThemeOption byKey(String? key) =>
      all.firstWhere((option) => option.key == key, orElse: () => lucentOrng);

  static String legacyAccentKey(String accent) => switch (accent) {
    'teal' => ayu.key,
    'violet' => rosePine.key,
    'orange' => lucentOrng.key,
    'pink' => rosePine.key,
    _ => lucentOrng.key,
  };
}

/// A user-selectable accent used by the dashboard CTA and the fasting ring.
class AppAccent {
  const AppAccent({
    required this.key,
    required this.nameKey,
    required this.color,
    required this.colors,
    this.stops = const [0, 0.35, 0.62, 1],
  });

  final String key;
  final String nameKey;
  final Color color;
  final List<Color> colors;
  final List<double> stops;

  Color get onColor =>
      color.computeLuminance() > 0.55 ? Colors.black : Colors.white;
}

class AppAccents {
  AppAccents._();

  static const amber = AppAccent(
    key: 'amber',
    nameKey: 'accent_amber',
    color: Color(0xFFF59E0B),
    colors: [
      Color(0xFFFFC107),
      Color(0xFFFF9800),
      Color(0xFFFF7043),
      Color(0xFFE91E63),
    ],
  );
  static const teal = AppAccent(
    key: 'teal',
    nameKey: 'accent_teal',
    color: Color(0xFF0F9D9D),
    colors: [
      Color(0xFF26C6DA),
      Color(0xFF00ACC1),
      Color(0xFF00897B),
      Color(0xFF43A047),
    ],
  );
  static const blue = AppAccent(
    key: 'blue',
    nameKey: 'accent_blue',
    color: Color(0xFF4F7CF7),
    colors: [
      Color(0xFF64B5F6),
      Color(0xFF2196F3),
      Color(0xFF3F51B5),
      Color(0xFF7E57C2),
    ],
  );
  static const rose = AppAccent(
    key: 'rose',
    nameKey: 'accent_rose',
    color: Color(0xFFD84A8A),
    colors: [
      Color(0xFFF48FB1),
      Color(0xFFEC407A),
      Color(0xFFAB47BC),
      Color(0xFF7E57C2),
    ],
  );
  static const green = AppAccent(
    key: 'green',
    nameKey: 'accent_green',
    color: Color(0xFF3E9B5F),
    colors: [
      Color(0xFFAED581),
      Color(0xFF66BB6A),
      Color(0xFF26A69A),
      Color(0xFF00897B),
    ],
  );

  static const all = <AppAccent>[amber, teal, blue, rose, green];

  static AppAccent byKey(String? key) =>
      all.firstWhere((option) => option.key == key, orElse: () => amber);
}

class AppTheme {
  AppTheme._();

  static ThemeData dark({
    AppThemeOption? option,
    MaterialYouColors? materialYou,
  }) {
    if (materialYou != null) {
      return _materialYouTheme(materialYou, Brightness.dark);
    }
    final selected = option ?? AppThemes.lucentOrng;
    final palette = selected.dark;
    final background = selected.backgroundFor(Brightness.dark);
    final surface = _mix(background, palette.ink, 0.07);
    final surfaceHigh = _mix(background, palette.ink, 0.13);
    final scheme = _buildScheme(
      selected: selected,
      brightness: Brightness.dark,
      background: background,
      surface: surface,
      surfaceHigh: surfaceHigh,
    );
    return _base(
      scheme: scheme,
      scaffoldBackground: background,
      surface: surface,
      onSurface: palette.ink,
    );
  }

  static ThemeData light({
    AppThemeOption? option,
    MaterialYouColors? materialYou,
  }) {
    if (materialYou != null) {
      return _materialYouTheme(materialYou, Brightness.light);
    }
    final selected = option ?? AppThemes.lucentOrng;
    final palette = selected.light;
    final background = selected.backgroundFor(Brightness.light);
    final surface = _mix(background, Colors.white, 0.55);
    final scheme = _buildScheme(
      selected: selected,
      brightness: Brightness.light,
      background: background,
      surface: surface,
      surfaceHigh: _mix(background, palette.ink, 0.06),
    );
    return _base(
      scheme: scheme,
      scaffoldBackground: background,
      surface: surface,
      onSurface: palette.ink,
    );
  }

  static ColorScheme _buildScheme({
    required AppThemeOption selected,
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color surfaceHigh,
  }) {
    final palette = brightness == Brightness.dark
        ? selected.dark
        : selected.light;
    return ColorScheme.fromSeed(
      seedColor: palette.primary,
      brightness: brightness,
    ).copyWith(
      primary: palette.primary,
      onPrimary: _onColor(palette.primary),
      secondary: palette.accent,
      onSecondary: _onColor(palette.accent),
      tertiary: palette.info,
      onTertiary: _onColor(palette.info),
      error: palette.error,
      onError: _onColor(palette.error),
      surface: surface,
      onSurface: palette.ink,
      surfaceContainerHighest: surfaceHigh,
      onSurfaceVariant: palette.ink.withValues(
        alpha: brightness == Brightness.dark ? 0.68 : 0.65,
      ),
      outline: palette.ink.withValues(alpha: 0.28),
      outlineVariant: palette.ink.withValues(alpha: 0.14),
    );
  }

  static ThemeData _materialYouTheme(
    MaterialYouColors colors,
    Brightness brightness,
  ) {
    final scheme = colors.schemeFor(brightness);
    final background = scheme.surface;
    final surface = scheme.surfaceContainer;
    // AppCard and several sheets use ColorScheme.surface as their fill. Keep
    // the scaffold at the wallpaper neutral while giving those surfaces the
    // next neutral step so cards stay visible, like in the built-in themes.
    final adjusted = scheme.copyWith(surface: surface);
    return _base(
      scheme: adjusted,
      scaffoldBackground: background,
      surface: surface,
      onSurface: adjusted.onSurface,
    );
  }

  static Color _mix(Color a, Color b, double t) => Color.lerp(a, b, t) ?? a;

  static Color _onColor(Color background) =>
      background.computeLuminance() > 0.55 ? Colors.black : Colors.white;

  static ThemeData _base({
    required ColorScheme scheme,
    required Color scaffoldBackground,
    required Color surface,
    required Color onSurface,
  }) {
    final isDark = scheme.brightness == Brightness.dark;
    final overlay =
        (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
            .copyWith(
              statusBarColor: Colors.transparent,
              systemNavigationBarColor: scaffoldBackground,
              systemNavigationBarIconBrightness: isDark
                  ? Brightness.light
                  : Brightness.dark,
            );
    final base = ThemeData(
      fontFamily: 'Nunito',
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        foregroundColor: onSurface,
        systemOverlayStyle: overlay,
        titleTextStyle: TextStyle(
          color: onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      dividerColor: onSurface.withValues(alpha: 0.08),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: scheme.primary.withValues(alpha: 0.18),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(fontSize: 12, color: onSurface.withValues(alpha: 0.8)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamilyFallback: const ['NotoSansThai'],
      ),
      primaryTextTheme: base.primaryTextTheme.apply(
        fontFamilyFallback: const ['NotoSansThai'],
      ),
    );
  }
}
