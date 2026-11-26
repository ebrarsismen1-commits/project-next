import 'package:flutter/material.dart';

import 'tokens.g.dart';

/// Semantic colour roles (FLUTTER_COMPONENT_SPECS §1). Feature code uses only these.
@immutable
class LevelColors extends ThemeExtension<LevelColors> {
  const LevelColors({
    required this.bg,
    required this.surface,
    required this.surfaceRaised,
    required this.surfaceSunken,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.inkTertiary,
    required this.lineDefault,
    required this.lineStrong,
    required this.brandPrimary,
    required this.onBrandPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.par,
    required this.parContainer,
    required this.onParContainer,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.focus,
    required this.macroProtein,
    required this.macroCarbs,
    required this.macroFat,
    required this.onCrew,
    required this.scrim,
    required this.skeleton,
    required this.skeletonHighlight,
    required this.crew,
  });

  final Color bg,
      surface,
      surfaceRaised,
      surfaceSunken,
      inkPrimary,
      inkSecondary,
      inkTertiary;
  final Color lineDefault,
      lineStrong,
      brandPrimary,
      onBrandPrimary,
      primaryContainer,
      onPrimaryContainer;
  final Color par,
      parContainer,
      onParContainer,
      error,
      onError,
      errorContainer,
      onErrorContainer,
      focus;
  final Color macroProtein,
      macroCarbs,
      macroFat,
      onCrew,
      scrim,
      skeleton,
      skeletonHighlight;
  final List<Color> crew;

  static const light = LevelColors(
    bg: LevelTokensLight.bg,
    surface: LevelTokensLight.surface,
    surfaceRaised: LevelTokensLight.surfaceRaised,
    surfaceSunken: LevelTokensLight.surfaceSunken,
    inkPrimary: LevelTokensLight.inkPrimary,
    inkSecondary: LevelTokensLight.inkSecondary,
    inkTertiary: LevelTokensLight.inkTertiary,
    lineDefault: LevelTokensLight.lineDefault,
    lineStrong: LevelTokensLight.lineStrong,
    brandPrimary: LevelTokensLight.brandPrimary,
    onBrandPrimary: LevelTokensLight.onBrandPrimary,
    primaryContainer: LevelTokensLight.primaryContainer,
    onPrimaryContainer: LevelTokensLight.onPrimaryContainer,
    par: LevelTokensLight.par,
    parContainer: LevelTokensLight.parContainer,
    onParContainer: LevelTokensLight.onParContainer,
    error: LevelTokensLight.error,
    onError: LevelTokensLight.onError,
    errorContainer: LevelTokensLight.errorContainer,
    onErrorContainer: LevelTokensLight.onErrorContainer,
    focus: LevelTokensLight.focus,
    macroProtein: LevelTokensLight.macroProtein,
    macroCarbs: LevelTokensLight.macroCarbs,
    macroFat: LevelTokensLight.macroFat,
    onCrew: LevelTokensLight.onCrew,
    scrim: LevelTokensLight.scrim,
    skeleton: LevelTokensLight.skeleton,
    skeletonHighlight: LevelTokensLight.skeletonHighlight,
    crew: LevelTokensLight.crew,
  );

  static const dark = LevelColors(
    bg: LevelTokensDark.bg,
    surface: LevelTokensDark.surface,
    surfaceRaised: LevelTokensDark.surfaceRaised,
    surfaceSunken: LevelTokensDark.surfaceSunken,
    inkPrimary: LevelTokensDark.inkPrimary,
    inkSecondary: LevelTokensDark.inkSecondary,
    inkTertiary: LevelTokensDark.inkTertiary,
    lineDefault: LevelTokensDark.lineDefault,
    lineStrong: LevelTokensDark.lineStrong,
    brandPrimary: LevelTokensDark.brandPrimary,
    onBrandPrimary: LevelTokensDark.onBrandPrimary,
    primaryContainer: LevelTokensDark.primaryContainer,
    onPrimaryContainer: LevelTokensDark.onPrimaryContainer,
    par: LevelTokensDark.par,
    parContainer: LevelTokensDark.parContainer,
    onParContainer: LevelTokensDark.onParContainer,
    error: LevelTokensDark.error,
    onError: LevelTokensDark.onError,
    errorContainer: LevelTokensDark.errorContainer,
    onErrorContainer: LevelTokensDark.onErrorContainer,
    focus: LevelTokensDark.focus,
    macroProtein: LevelTokensDark.macroProtein,
    macroCarbs: LevelTokensDark.macroCarbs,
    macroFat: LevelTokensDark.macroFat,
    onCrew: LevelTokensDark.onCrew,
    scrim: LevelTokensDark.scrim,
    skeleton: LevelTokensDark.skeleton,
    skeletonHighlight: LevelTokensDark.skeletonHighlight,
    crew: LevelTokensDark.crew,
  );

  static LevelColors of(BuildContext context) =>
      Theme.of(context).extension<LevelColors>()!;

  @override
  LevelColors copyWith() => this;

  @override
  LevelColors lerp(ThemeExtension<LevelColors>? other, double t) {
    if (other is! LevelColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return LevelColors(
      bg: l(bg, other.bg),
      surface: l(surface, other.surface),
      surfaceRaised: l(surfaceRaised, other.surfaceRaised),
      surfaceSunken: l(surfaceSunken, other.surfaceSunken),
      inkPrimary: l(inkPrimary, other.inkPrimary),
      inkSecondary: l(inkSecondary, other.inkSecondary),
      inkTertiary: l(inkTertiary, other.inkTertiary),
      lineDefault: l(lineDefault, other.lineDefault),
      lineStrong: l(lineStrong, other.lineStrong),
      brandPrimary: l(brandPrimary, other.brandPrimary),
      onBrandPrimary: l(onBrandPrimary, other.onBrandPrimary),
      primaryContainer: l(primaryContainer, other.primaryContainer),
      onPrimaryContainer: l(onPrimaryContainer, other.onPrimaryContainer),
      par: l(par, other.par),
      parContainer: l(parContainer, other.parContainer),
      onParContainer: l(onParContainer, other.onParContainer),
      error: l(error, other.error),
      onError: l(onError, other.onError),
      errorContainer: l(errorContainer, other.errorContainer),
      onErrorContainer: l(onErrorContainer, other.onErrorContainer),
      focus: l(focus, other.focus),
      macroProtein: l(macroProtein, other.macroProtein),
      macroCarbs: l(macroCarbs, other.macroCarbs),
      macroFat: l(macroFat, other.macroFat),
      onCrew: l(onCrew, other.onCrew),
      scrim: l(scrim, other.scrim),
      skeleton: l(skeleton, other.skeleton),
      skeletonHighlight: l(skeletonHighlight, other.skeletonHighlight),
      crew: [for (var i = 0; i < crew.length; i++) l(crew[i], other.crew[i])],
    );
  }
}

/// Tabular numeric styles (Plex Mono in Latin locales, Plex Sans Arabic in `ar`).
@immutable
class LevelNumerics extends ThemeExtension<LevelNumerics> {
  const LevelNumerics({
    required this.score,
    required this.row,
    required this.inline,
  });
  final TextStyle score, row, inline;

  static LevelNumerics of(BuildContext context) =>
      Theme.of(context).extension<LevelNumerics>()!;

  @override
  LevelNumerics copyWith() => this;

  @override
  LevelNumerics lerp(ThemeExtension<LevelNumerics>? other, double t) => this;
}

abstract final class LevelSpace {
  static const s2 = 2.0,
      s4 = 4.0,
      s8 = 8.0,
      s12 = 12.0,
      s16 = 16.0,
      s20 = 20.0,
      s24 = 24.0,
      s32 = 32.0;
  static const s40 = 40.0, s48 = 48.0, s64 = 64.0;
}

abstract final class LevelRadius {
  static const xs = 2.0, sm = 4.0, md = 6.0, lg = 10.0;
}

abstract final class LevelMotion {
  static const fast = Duration(milliseconds: 120);
  static const base = Duration(milliseconds: 200);
  static const slow = Duration(milliseconds: 300);
  static const fill = Duration(milliseconds: 450);
}

FontWeight _w(int w) => FontWeight.values[(w ~/ 100) - 1];

TextStyle _style(LevelTypeSpec s, Color ink, {bool tabular = false}) =>
    TextStyle(
      fontFamily: s.family,
      fontWeight: _w(s.weight),
      fontSize: s.size,
      height: s.height,
      letterSpacing: s.letterSpacingEm * s.size,
      color: ink,
      fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
    );

ThemeData levelTheme(Brightness brightness, Locale locale) {
  final c = brightness == Brightness.dark
      ? LevelColors.dark
      : LevelColors.light;
  final ar = locale.languageCode == 'ar';
  LevelTypeSpec pick(LevelTypeSpec latin, LevelTypeSpec arabic) =>
      ar ? arabic : latin;
  final text = TextTheme(
    displayLarge: _style(
      pick(LevelTypeLatin.display, LevelTypeArabic.display),
      c.inkPrimary,
    ),
    headlineMedium: _style(
      pick(LevelTypeLatin.title1, LevelTypeArabic.title1),
      c.inkPrimary,
    ),
    titleLarge: _style(
      pick(LevelTypeLatin.title2, LevelTypeArabic.title2),
      c.inkPrimary,
    ),
    titleMedium: _style(
      pick(LevelTypeLatin.headline, LevelTypeArabic.headline),
      c.inkPrimary,
    ),
    bodyLarge: _style(
      pick(LevelTypeLatin.body, LevelTypeArabic.body),
      c.inkPrimary,
    ),
    bodyMedium: _style(
      pick(LevelTypeLatin.callout, LevelTypeArabic.callout),
      c.inkPrimary,
    ),
    labelLarge: _style(
      pick(LevelTypeLatin.subhead, LevelTypeArabic.subhead),
      c.inkPrimary,
    ).copyWith(fontWeight: FontWeight.w600),
    bodySmall: _style(
      pick(LevelTypeLatin.footnote, LevelTypeArabic.footnote),
      c.inkSecondary,
    ),
    labelMedium: _style(
      pick(LevelTypeLatin.caption, LevelTypeArabic.caption),
      c.inkSecondary,
    ),
  );
  TextStyle num(LevelTypeSpec s) {
    final st = _style(s, c.inkPrimary, tabular: true);
    return st.copyWith(
      fontFamily: ar ? 'IBMPlexSansArabic' : 'IBMPlexSans',
      letterSpacing: 0,
    );
  }

  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.brandPrimary,
    onPrimary: c.onBrandPrimary,
    primaryContainer: c.primaryContainer,
    onPrimaryContainer: c.onPrimaryContainer,
    secondary: c.inkSecondary,
    onSecondary: c.surface,
    error: c.error,
    onError: c.onError,
    errorContainer: c.errorContainer,
    onErrorContainer: c.onErrorContainer,
    surface: c.surface,
    onSurface: c.inkPrimary,
    surfaceContainerHighest: c.surfaceSunken,
    outline: c.lineStrong,
    outlineVariant: c.lineDefault,
    scrim: c.scrim,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.bg,
    fontFamily: ar ? 'IBMPlexSansArabic' : 'IBMPlexSans',
    textTheme: text,
    extensions: [
      c,
      LevelNumerics(
        score: num(LevelTypeNumeric.score),
        row: num(LevelTypeNumeric.row),
        inline: num(LevelTypeNumeric.inline),
      ),
    ],
    appBarTheme: AppBarTheme(
      backgroundColor: c.bg,
      foregroundColor: c.inkPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.surface,
      indicatorColor: c.primaryContainer,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected)
              ? c.brandPrimary
              : c.inkSecondary,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => text.labelMedium!.copyWith(
          color: s.contains(WidgetState.selected)
              ? c.brandPrimary
              : c.inkSecondary,
        ),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: c.lineDefault,
      space: 1,
      thickness: 1,
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.brandPrimary : c.lineStrong,
      ),
      thumbColor: WidgetStatePropertyAll(c.surface),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surfaceRaised,
      modalBarrierColor: c.scrim,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadiusDirectional.vertical(
          top: Radius.circular(LevelRadius.lg),
        ),
      ),
    ),
  );
}
