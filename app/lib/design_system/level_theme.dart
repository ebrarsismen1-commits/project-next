// LevelColors body is generated from the v1.2 role list (tokens.g.dart); keep the field list in sync with
// tool/gen_tokens.py ROLE_MAP. REDESIGN_V1_2 §2 (D-064, D-065).
import 'package:flutter/material.dart';

import 'tokens.g.dart';

/// Semantic colour roles (FLUTTER_COMPONENT_SPECS §1, REDESIGN_V1_2 §2). Feature code uses only these.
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
    required this.actionNeutral,
    required this.onActionNeutral,
    required this.actionTonal,
    required this.onActionTonal,
    required this.heroSurface,
    required this.heroInk,
    required this.heroInkMuted,
    required this.heroTrack,
    required this.heroFill,
    required this.heroPar,
    required this.chartBar,
    required this.chartBarToday,
    required this.chartBarEmpty,
    required this.tabSelected,
    required this.tabSelectedPill,
    required this.tabUnselected,
    required this.crew,
    required this.isDark,
  });

  final Color bg,
      surface,
      surfaceRaised,
      surfaceSunken,
      inkPrimary,
      inkSecondary,
      inkTertiary,
      lineDefault,
      lineStrong,
      brandPrimary,
      onBrandPrimary,
      primaryContainer,
      onPrimaryContainer,
      par,
      parContainer,
      onParContainer,
      error,
      onError,
      errorContainer,
      onErrorContainer,
      focus,
      macroProtein,
      macroCarbs,
      macroFat,
      onCrew,
      scrim,
      skeleton,
      skeletonHighlight,
      actionNeutral,
      onActionNeutral,
      actionTonal,
      onActionTonal,
      heroSurface,
      heroInk,
      heroInkMuted,
      heroTrack,
      heroFill,
      heroPar,
      chartBar,
      chartBarToday,
      chartBarEmpty,
      tabSelected,
      tabSelectedPill,
      tabUnselected;
  final List<Color> crew;
  final bool isDark;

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
    actionNeutral: LevelTokensLight.actionNeutral,
    onActionNeutral: LevelTokensLight.onActionNeutral,
    actionTonal: LevelTokensLight.actionTonal,
    onActionTonal: LevelTokensLight.onActionTonal,
    heroSurface: LevelTokensLight.heroSurface,
    heroInk: LevelTokensLight.heroInk,
    heroInkMuted: LevelTokensLight.heroInkMuted,
    heroTrack: LevelTokensLight.heroTrack,
    heroFill: LevelTokensLight.heroFill,
    heroPar: LevelTokensLight.heroPar,
    chartBar: LevelTokensLight.chartBar,
    chartBarToday: LevelTokensLight.chartBarToday,
    chartBarEmpty: LevelTokensLight.chartBarEmpty,
    tabSelected: LevelTokensLight.tabSelected,
    tabSelectedPill: LevelTokensLight.tabSelectedPill,
    tabUnselected: LevelTokensLight.tabUnselected,
    crew: LevelTokensLight.crew,
    isDark: false,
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
    actionNeutral: LevelTokensDark.actionNeutral,
    onActionNeutral: LevelTokensDark.onActionNeutral,
    actionTonal: LevelTokensDark.actionTonal,
    onActionTonal: LevelTokensDark.onActionTonal,
    heroSurface: LevelTokensDark.heroSurface,
    heroInk: LevelTokensDark.heroInk,
    heroInkMuted: LevelTokensDark.heroInkMuted,
    heroTrack: LevelTokensDark.heroTrack,
    heroFill: LevelTokensDark.heroFill,
    heroPar: LevelTokensDark.heroPar,
    chartBar: LevelTokensDark.chartBar,
    chartBarToday: LevelTokensDark.chartBarToday,
    chartBarEmpty: LevelTokensDark.chartBarEmpty,
    tabSelected: LevelTokensDark.tabSelected,
    tabSelectedPill: LevelTokensDark.tabSelectedPill,
    tabUnselected: LevelTokensDark.tabUnselected,
    crew: LevelTokensDark.crew,
    isDark: true,
  );

  static LevelColors of(BuildContext context) =>
      Theme.of(context).extension<LevelColors>()!;

  /// Par-line glow on dark (§2); dropped in light and under high contrast.
  List<BoxShadow> parGlow(BuildContext context) =>
      isDark && !MediaQuery.highContrastOf(context)
      ? const [BoxShadow(color: Color(0x8CFFC233), blurRadius: 10)]
      : const [];

  /// FuelScope (§6): the brand role becomes the neutral action, so nothing in Fuel can paint volt.
  LevelColors fuel() => copyWith(
    brandPrimary: actionNeutral,
    onBrandPrimary: onActionNeutral,
    primaryContainer: actionTonal,
    onPrimaryContainer: onActionTonal,
  );

  @override
  LevelColors copyWith({
    Color? bg,
    Color? surface,
    Color? surfaceRaised,
    Color? surfaceSunken,
    Color? inkPrimary,
    Color? inkSecondary,
    Color? inkTertiary,
    Color? lineDefault,
    Color? lineStrong,
    Color? brandPrimary,
    Color? onBrandPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? par,
    Color? parContainer,
    Color? onParContainer,
    Color? error,
    Color? onError,
    Color? errorContainer,
    Color? onErrorContainer,
    Color? focus,
    Color? macroProtein,
    Color? macroCarbs,
    Color? macroFat,
    Color? onCrew,
    Color? scrim,
    Color? skeleton,
    Color? skeletonHighlight,
    Color? actionNeutral,
    Color? onActionNeutral,
    Color? actionTonal,
    Color? onActionTonal,
    Color? heroSurface,
    Color? heroInk,
    Color? heroInkMuted,
    Color? heroTrack,
    Color? heroFill,
    Color? heroPar,
    Color? chartBar,
    Color? chartBarToday,
    Color? chartBarEmpty,
    Color? tabSelected,
    Color? tabSelectedPill,
    Color? tabUnselected,
  }) => LevelColors(
    bg: bg ?? this.bg,
    surface: surface ?? this.surface,
    surfaceRaised: surfaceRaised ?? this.surfaceRaised,
    surfaceSunken: surfaceSunken ?? this.surfaceSunken,
    inkPrimary: inkPrimary ?? this.inkPrimary,
    inkSecondary: inkSecondary ?? this.inkSecondary,
    inkTertiary: inkTertiary ?? this.inkTertiary,
    lineDefault: lineDefault ?? this.lineDefault,
    lineStrong: lineStrong ?? this.lineStrong,
    brandPrimary: brandPrimary ?? this.brandPrimary,
    onBrandPrimary: onBrandPrimary ?? this.onBrandPrimary,
    primaryContainer: primaryContainer ?? this.primaryContainer,
    onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
    par: par ?? this.par,
    parContainer: parContainer ?? this.parContainer,
    onParContainer: onParContainer ?? this.onParContainer,
    error: error ?? this.error,
    onError: onError ?? this.onError,
    errorContainer: errorContainer ?? this.errorContainer,
    onErrorContainer: onErrorContainer ?? this.onErrorContainer,
    focus: focus ?? this.focus,
    macroProtein: macroProtein ?? this.macroProtein,
    macroCarbs: macroCarbs ?? this.macroCarbs,
    macroFat: macroFat ?? this.macroFat,
    onCrew: onCrew ?? this.onCrew,
    scrim: scrim ?? this.scrim,
    skeleton: skeleton ?? this.skeleton,
    skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
    actionNeutral: actionNeutral ?? this.actionNeutral,
    onActionNeutral: onActionNeutral ?? this.onActionNeutral,
    actionTonal: actionTonal ?? this.actionTonal,
    onActionTonal: onActionTonal ?? this.onActionTonal,
    heroSurface: heroSurface ?? this.heroSurface,
    heroInk: heroInk ?? this.heroInk,
    heroInkMuted: heroInkMuted ?? this.heroInkMuted,
    heroTrack: heroTrack ?? this.heroTrack,
    heroFill: heroFill ?? this.heroFill,
    heroPar: heroPar ?? this.heroPar,
    chartBar: chartBar ?? this.chartBar,
    chartBarToday: chartBarToday ?? this.chartBarToday,
    chartBarEmpty: chartBarEmpty ?? this.chartBarEmpty,
    tabSelected: tabSelected ?? this.tabSelected,
    tabSelectedPill: tabSelectedPill ?? this.tabSelectedPill,
    tabUnselected: tabUnselected ?? this.tabUnselected,
    crew: crew,
    isDark: isDark,
  );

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
      actionNeutral: l(actionNeutral, other.actionNeutral),
      onActionNeutral: l(onActionNeutral, other.onActionNeutral),
      actionTonal: l(actionTonal, other.actionTonal),
      onActionTonal: l(onActionTonal, other.onActionTonal),
      heroSurface: l(heroSurface, other.heroSurface),
      heroInk: l(heroInk, other.heroInk),
      heroInkMuted: l(heroInkMuted, other.heroInkMuted),
      heroTrack: l(heroTrack, other.heroTrack),
      heroFill: l(heroFill, other.heroFill),
      heroPar: l(heroPar, other.heroPar),
      chartBar: l(chartBar, other.chartBar),
      chartBarToday: l(chartBarToday, other.chartBarToday),
      chartBarEmpty: l(chartBarEmpty, other.chartBarEmpty),
      tabSelected: l(tabSelected, other.tabSelected),
      tabSelectedPill: l(tabSelectedPill, other.tabSelectedPill),
      tabUnselected: l(tabUnselected, other.tabUnselected),
      crew: [for (var i = 0; i < crew.length; i++) l(crew[i], other.crew[i])],
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

/// Numeric styles (REDESIGN_V1_2 §3): Plex Sans (Sans Arabic in `ar`) with tabular figures.
/// A value and its unit are two spans. `meta` (Plex Mono) is only for error codes and rule versions.
@immutable
class LevelNumerics extends ThemeExtension<LevelNumerics> {
  const LevelNumerics({
    required this.mega,
    required this.hero,
    required this.display,
    required this.score,
    required this.row,
    required this.inline,
    required this.unit,
    required this.meta,
    required this.label,
  });
  final TextStyle mega, hero, display, score, row, inline, unit, meta, label;

  static LevelNumerics of(BuildContext context) =>
      Theme.of(context).extension<LevelNumerics>()!;

  @override
  LevelNumerics copyWith() => this;

  @override
  LevelNumerics lerp(ThemeExtension<LevelNumerics>? other, double t) => this;
}

/// Named text roles for sizes screens used to set inline (D-074 prep). Values are today's, so screens look
/// the same; a new type scale changes them here only.
extension LevelTextRoles on TextTheme {
  /// Challenge / crew name in a list row.
  TextStyle get listTitle =>
      titleMedium!.copyWith(fontSize: 16, fontWeight: FontWeight.w700);

  /// A person or food name in a board / log row.
  TextStyle get rowName =>
      bodyLarge!.copyWith(fontWeight: FontWeight.w600, fontSize: 16);

  /// Meal section header (Fuel).
  TextStyle get sectionTitle =>
      titleMedium!.copyWith(fontSize: 18, fontWeight: FontWeight.w700);

  /// Onboarding / flow question (Pist §4.3): Plex 600 28, sentence case — calm, never Big Shoulders.
  TextStyle get questionTitle => titleLarge!.copyWith(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: 1.15,
  );

  /// Text-button label (e.g. account delete row).
  TextStyle get actionLabel =>
      bodyMedium!.copyWith(fontSize: 15, fontWeight: FontWeight.w600);
}

/// Named numeric roles beside the base LevelNumerics sizes (D-074 prep), at today's values.
extension LevelNumericRoles on LevelNumerics {
  TextStyle get scoreSmall => score.copyWith(fontSize: 20);
  TextStyle get scoreLarge => score.copyWith(fontSize: 32);
  TextStyle get heroSmall => hero.copyWith(fontSize: 32);
  TextStyle get megaCompact => mega.copyWith(fontSize: 72);
  TextStyle get unitLarge =>
      unit.copyWith(fontSize: 20, fontWeight: FontWeight.w600);
  TextStyle get dayLabel => label.copyWith(fontSize: 15);

  /// Crew invite code.
  TextStyle get code => display.copyWith(fontSize: 48, letterSpacing: 2);
  TextStyle get inlineSmall => inline.copyWith(fontSize: 11);
}

/// D-075 Pist colours (tokens v2.0 color.*.pist): lanes, runners, the amber finish line, positions.
class LevelPistColors {
  const LevelPistColors({
    required this.laneLine,
    required this.laneSeparator,
    required this.laneTrack,
    required this.laneFillYou,
    required this.laneFillOther,
    required this.runnerYou,
    required this.onRunnerYou,
    required this.runnerOther,
    required this.onRunnerOther,
    required this.finishLine,
    required this.position,
    required this.positionYou,
    required this.laneNumberIdle,
    required this.laneNumberActive,
    required this.tabEdgeActive,
    required this.todayOutline,
    required this.dashed,
  });
  final Color laneLine,
      laneSeparator,
      laneTrack,
      laneFillYou,
      laneFillOther,
      runnerYou,
      onRunnerYou,
      runnerOther,
      onRunnerOther,
      finishLine,
      position,
      positionYou,
      laneNumberIdle,
      laneNumberActive,
      tabEdgeActive,
      todayOutline,
      dashed;

  static const dark = LevelPistColors(
    laneLine: LevelPistDark.laneLine,
    laneSeparator: LevelPistDark.laneSeparator,
    laneTrack: LevelPistDark.laneTrack,
    laneFillYou: LevelPistDark.laneFillYou,
    laneFillOther: LevelPistDark.laneFillOther,
    runnerYou: LevelPistDark.runnerYou,
    onRunnerYou: LevelPistDark.onRunnerYou,
    runnerOther: LevelPistDark.runnerOther,
    onRunnerOther: LevelPistDark.onRunnerOther,
    finishLine: LevelPistDark.finishLine,
    position: LevelPistDark.position,
    positionYou: LevelPistDark.positionYou,
    laneNumberIdle: LevelPistDark.laneNumberIdle,
    laneNumberActive: LevelPistDark.laneNumberActive,
    tabEdgeActive: LevelPistDark.tabEdgeActive,
    todayOutline: LevelPistDark.todayOutline,
    dashed: LevelPistDark.dashed,
  );
  static const light = LevelPistColors(
    laneLine: LevelPistLight.laneLine,
    laneSeparator: LevelPistLight.laneSeparator,
    laneTrack: LevelPistLight.laneTrack,
    laneFillYou: LevelPistLight.laneFillYou,
    laneFillOther: LevelPistLight.laneFillOther,
    runnerYou: LevelPistLight.runnerYou,
    onRunnerYou: LevelPistLight.onRunnerYou,
    runnerOther: LevelPistLight.runnerOther,
    onRunnerOther: LevelPistLight.onRunnerOther,
    finishLine: LevelPistLight.finishLine,
    position: LevelPistLight.position,
    positionYou: LevelPistLight.positionYou,
    laneNumberIdle: LevelPistLight.laneNumberIdle,
    laneNumberActive: LevelPistLight.laneNumberActive,
    tabEdgeActive: LevelPistLight.tabEdgeActive,
    todayOutline: LevelPistLight.todayOutline,
    dashed: LevelPistLight.dashed,
  );

  static LevelPistColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// A Pist display style (tokens v2.0 typography.pist, Big Shoulders Display). The variable font defaults to
/// wght 100, so the weight is always set; glyphs it lacks (Arabic) fall back to IBM Plex Sans Arabic.
/// Pist §4.3/§4.4 codes (crew join and invite): IBM Plex Mono 600 with +0.2em tracking. Callers keep the
/// code LTR and isolated.
TextStyle pistCode(double size, {required Color color}) => TextStyle(
  fontFamily: 'IBMPlexMono',
  fontSize: size,
  fontWeight: FontWeight.w600,
  letterSpacing: size * 0.2,
  height: 1.2,
  color: color,
);

TextStyle pistStyle(LevelTypeSpec s, {required Color color}) => TextStyle(
  fontFamily: 'BigShouldersDisplay',
  fontFamilyFallback: const ['IBMPlexSansArabic', 'IBMPlexSans'],
  fontSize: s.size,
  height: s.height,
  letterSpacing: s.letterSpacingEm * s.size,
  fontWeight: _w(s.weight),
  fontVariations: [FontVariation('wght', s.weight.toDouble())],
  color: color,
);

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

  /// Screen gutter (v1.2).
  static const gutter = 20.0;
}

abstract final class LevelRadius {
  static const xs = 2.0,
      sm = 4.0,
      bar = 6.0,
      md = 10.0,
      lg = 20.0,
      pill = 999.0;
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
  final pist = brightness == Brightness.dark
      ? LevelPistColors.dark
      : LevelPistColors.light;
  final ar = locale.languageCode == 'ar';
  final sans = ar ? 'IBMPlexSansArabic' : 'IBMPlexSans';
  LevelTypeSpec pick(LevelTypeSpec latin, LevelTypeSpec arabic) =>
      ar ? arabic : latin;
  TextStyle latin(LevelTypeSpec s, Color ink) => _style(s, ink).copyWith(
    fontFamily: sans,
    letterSpacing: ar ? 0 : null,
    fontSize: s.size + (ar ? 1 : 0),
  );
  final text = TextTheme(
    displayLarge: latin(LevelTypeLatin.onboardingTitle, c.inkPrimary),
    // D-075 Pist: screen titles in stadium paint (Latin only; Arabic keeps Plex Sans Arabic).
    headlineMedium: ar
        ? latin(LevelTypeLatin.screenTitle, c.inkPrimary)
        : latin(LevelTypeLatin.screenTitle, c.inkPrimary).copyWith(
            fontFamily: 'BigShouldersDisplay',
            fontSize: LevelTypeLatin.screenTitle.size * 1.35,
            height: 1.0,
            letterSpacing: 0.5,
            fontWeight: FontWeight.w900,
            fontVariations: const [FontVariation('wght', 900)],
          ),
    titleLarge: _style(
      pick(LevelTypeLatin.title2, LevelTypeArabic.title2),
      c.inkPrimary,
    ).copyWith(fontWeight: FontWeight.w700),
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
    ).copyWith(fontWeight: FontWeight.w700, fontSize: ar ? 17 : 16),
    bodySmall: _style(
      pick(LevelTypeLatin.footnote, LevelTypeArabic.footnote),
      c.inkSecondary,
    ),
    labelMedium: _style(
      pick(LevelTypeLatin.caption, LevelTypeArabic.caption),
      c.inkSecondary,
    ),
  );
  TextStyle num(LevelTypeSpec s, {Color? color}) =>
      _style(s, color ?? c.inkPrimary, tabular: true).copyWith(
        fontFamily: s.family == 'IBMPlexMono' ? s.family : sans,
        letterSpacing: ar ? 0 : null,
      );
  // D-075 Pist: stadium-paint numerals (Big Shoulders Display, OFL) for the large figures. The variable
  // font defaults to wght 100, so the weight is always set. It has no tabular figures (Brand tokens v2).
  TextStyle paint(LevelTypeSpec s, {double scale = 1.18, int wght = 800}) =>
      num(s).copyWith(
        fontFamily: 'BigShouldersDisplay',
        fontSize: s.size * scale,
        height: 0.92,
        letterSpacing: 0,
        fontWeight: _w(wght),
        fontVariations: [FontVariation('wght', wght.toDouble())],
        fontFeatures: const [],
      );
  final numerics = LevelNumerics(
    mega: paint(LevelTypeNumeric.mega, scale: 1.45, wght: 800),
    hero: paint(LevelTypeNumeric.hero, scale: 1.3),
    display: paint(LevelTypeNumeric.display),
    score: paint(LevelTypeNumeric.score, scale: 1.2, wght: 800),
    row: num(LevelTypeNumeric.row),
    inline: num(LevelTypeNumeric.inline),
    unit: num(
      LevelTypeNumeric.unit,
      color: c.inkSecondary,
    ).copyWith(fontSize: LevelTypeNumeric.unit.size + (ar ? 1 : 0)),
    meta: num(LevelTypeNumeric.meta, color: c.inkTertiary),
    label: latin(LevelTypeLatin.label, c.inkSecondary),
  );

  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.brandPrimary,
    onPrimary: c.onBrandPrimary,
    primaryContainer: c.primaryContainer,
    onPrimaryContainer: c.onPrimaryContainer,
    secondary: c.inkSecondary,
    onSecondary: c.bg,
    secondaryContainer: c.actionTonal,
    onSecondaryContainer: c.onActionTonal,
    error: c.error,
    onError: c.onError,
    errorContainer: c.errorContainer,
    onErrorContainer: c.onErrorContainer,
    surface: c.bg,
    onSurface: c.inkPrimary,
    onSurfaceVariant: c.inkSecondary,
    surfaceContainerHigh: c.surfaceRaised,
    surfaceContainerHighest: c.surfaceSunken,
    surfaceTint: Colors.transparent,
    outline: c.lineStrong,
    outlineVariant: c.lineDefault,
    scrim: c.scrim,
    inverseSurface: c.inkPrimary,
    onInverseSurface: c.bg,
  );
  const pill = StadiumBorder();
  final raisedShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(LevelRadius.lg),
    side: c.isDark ? BorderSide.none : BorderSide(color: c.lineDefault),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.bg,
    canvasColor: c.bg,
    fontFamily: sans,
    textTheme: text,
    splashFactory: InkSparkle.splashFactory,
    extensions: [c, numerics],
    appBarTheme: AppBarTheme(
      backgroundColor: c.bg,
      foregroundColor: c.inkPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleMedium,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 64,
      indicatorColor: c.tabSelectedPill,
      indicatorShape: pill,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          size: 24,
          color: s.contains(WidgetState.selected)
              ? c.tabSelected
              : c.tabUnselected,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => text.labelMedium!.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: s.contains(WidgetState.selected)
              ? c.tabSelected
              : c.tabUnselected,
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
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? c.onBrandPrimary
            : (c.isDark ? c.inkPrimary : Colors.white),
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: pill,
        minimumSize: const Size(88, 52),
        textStyle: text.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: pill,
        minimumSize: const Size(88, 52),
        foregroundColor: c.inkPrimary,
        side: BorderSide(color: c.lineStrong, width: 1.5),
        textStyle: text.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: pill,
        foregroundColor: c.brandPrimary,
        textStyle: text.labelLarge,
      ),
    ),
    // Pist §3.4 filter chips: square-ish (radius 3), lane-line border; selected = ink text + 1.5 ink border,
    // no fill, no check. Volt never marks a chip selection.
    chipTheme: ChipThemeData(
      backgroundColor: Colors.transparent,
      selectedColor: Colors.transparent,
      showCheckmark: false,
      side: WidgetStateBorderSide.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? BorderSide(color: c.inkPrimary, width: 1.5)
            : BorderSide(color: pist.laneLine),
      ),
      labelStyle: text.bodyMedium!.copyWith(
        color: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? c.inkPrimary
              : c.inkSecondary,
        ),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
    ),
    // Pist §4.5 / §4.1: fields are underlines, not boxes. Focus is ink (never volt; Fuel shares this theme).
    inputDecorationTheme: InputDecorationTheme(
      filled: false,
      border: UnderlineInputBorder(borderSide: BorderSide(color: c.lineStrong)),
      enabledBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: c.lineStrong),
      ),
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: c.inkPrimary, width: 2),
      ),
    ),
    // Pist §3.2: sheets sit on `surface` (no grain), radius 20 at the top, 36×4 grabber in line.strong.
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      modalBarrierColor: c.scrim,
      elevation: 0,
      showDragHandle: true,
      dragHandleColor: c.lineStrong,
      dragHandleSize: const Size(36, 4),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(LevelRadius.lg),
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surfaceRaised,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: raisedShape,
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyMedium!.copyWith(color: c.inkSecondary),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.inkPrimary,
      contentTextStyle: text.bodyMedium!.copyWith(color: c.bg),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LevelRadius.md),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: c.surfaceRaised,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LevelRadius.md),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.inkSecondary),
  );
}

/// FuelScope (REDESIGN_V1_2 §6): swaps the brand role for the neutral action in the whole Fuel
/// subtree, so neither Lv widgets nor default Material widgets can paint volt there (D-017, D-064).
class FuelScope extends StatelessWidget {
  const FuelScope({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = LevelColors.of(context).fuel();
    return Theme(
      data: theme.copyWith(
        colorScheme: theme.colorScheme.copyWith(
          primary: c.brandPrimary,
          onPrimary: c.onBrandPrimary,
          primaryContainer: c.primaryContainer,
          onPrimaryContainer: c.onPrimaryContainer,
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            shape: const StadiumBorder(),
            foregroundColor: c.inkPrimary,
            textStyle: theme.textTheme.labelLarge,
          ),
        ),
        switchTheme: theme.switchTheme.copyWith(
          trackColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected)
                ? c.actionNeutral
                : c.lineStrong,
          ),
          thumbColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected)
                ? c.onActionNeutral
                : (c.isDark ? c.inkPrimary : Colors.white),
          ),
        ),
        extensions: [c, LevelNumerics.of(context)],
      ),
      child: child,
    );
  }
}
