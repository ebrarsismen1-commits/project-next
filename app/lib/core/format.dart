// Shared locale formatting (Brand round 2: R2-3, R2-4, R2-5; DD-032).
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;

import '../l10n/gen/app_localizations.dart';

enum DigitStyle { western, eastern }

/// The one digit setting for the whole app (Brand R2-4 / R4-1). Every NumberFormat and DateFormat
/// goes through the helpers below, so dates and numbers always match. S-015 ("Rakamlar") sets this
/// once that screen exists; until then it stays Western and S-015 offers no choice.
DigitStyle digitStyle = DigitStyle.western;

bool get _eastern => digitStyle == DigitStyle.eastern;

/// Eastern Arabic digits come from the `ar_EG` number symbols; other locales are unchanged.
String? _numLocale(String? loc) =>
    _eastern && (loc?.startsWith('ar') ?? false) ? 'ar_EG' : loc;

DateFormat appDigits(DateFormat f) => f..useNativeDigits = _eastern;
NumberFormat appDecimal(String? loc) =>
    NumberFormat.decimalPattern(_numLocale(loc));
NumberFormat appCompact(String? loc) =>
    NumberFormat.compact(locale: _numLocale(loc));

/// One decimal in the locale's separator: tr "0,0", en "0.0" (DD-032). Use for every km/mi value; never
/// `toStringAsFixed`, which is always a dot.
NumberFormat appDecimal1(String? loc) => NumberFormat.decimalPatternDigits(
  locale: _numLocale(loc),
  decimalDigits: 1,
);
NumberFormat appPercent(String? loc) =>
    NumberFormat.percentPattern(_numLocale(loc));

/// True in a right-to-left layout (ar). For files that import all of `intl`, whose TextDirection shadows
/// Flutter's.
bool isRtl(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl;

/// Wraps a pre-formatted value (number, number + unit) in an LTR isolate when the surrounding
/// text is RTL, so "41,912 / 55,800" never reorders inside an Arabic sentence (DD-032).
String bidi(BuildContext context, String value) =>
    Directionality.of(context) == TextDirection.rtl
    ? '\u2066$value\u2069'
    : value;

/// Pist review R1 P2-3: above 1.35× text, leading crests, icons and avatars sit on the first line of the
/// text beside them (top-aligned) instead of floating in the middle of a tall block.
CrossAxisAlignment leadAlign(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > 1.35
    ? CrossAxisAlignment.start
    : CrossAxisAlignment.center;

/// Inline icons grow with text up to 1.6× (lock, chevrons).
double iconScale(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);

/// Profile preferences from S-015/S-016 (server `/me`). Distances show in miles when imperial;
/// the log sheet lists the user's sport shortcuts first. Never used for scoring or par.
bool unitsImperial = false;
List<String> sportShortcuts = const [];

const metresPerMile = 1609.344;

void applyPrefs(Map me) {
  digitStyle = me['digit_style'] == 'eastern'
      ? DigitStyle.eastern
      : DigitStyle.western;
  unitsImperial = me['units'] == 'imperial';
  sportShortcuts = [
    for (final s in (me['sport_shortcuts'] as List?) ?? const []) s as String,
  ];
}

/// Rules version for display: "rules-1.1.0" → "1.1.0" (Brand sweep: the internal id prefix stays hidden).
String ruleVersionLabel(Object? v) {
  final s = '$v';
  return s.startsWith('rules-') ? s.substring('rules-'.length) : s;
}

/// The platform's health source for `{platform}` copy (D-071): Apple Health on iOS, Health Connect only on
/// Android. Brand words the strings so the name takes no case suffix (DD-036); never add one here.
String healthPlatformName(AppLocalizations l) =>
    defaultTargetPlatform == TargetPlatform.android
    ? l.sourceHealthConnect
    : l.sourceAppleHealth;

/// Locale-aware uppercase for the Pist UPPER type roles (Brand tokens v2): Dart's toUpperCase maps
/// i→I, but Turkish and Azerbaijani need i→İ and ı→I.
String upperFor(Locale locale, String s) {
  if (locale.languageCode == 'tr' || locale.languageCode == 'az') {
    s = s.replaceAll('i', 'İ').replaceAll('ı', 'I');
  }
  return s.toUpperCase();
}

/// [upperFor] for our own label text only: every substring in [asTyped] (challenge, crew and person names the
/// user typed) keeps its casing. Governance rule: never apply locale uppercasing to user-entered text.
String upperExcept(Locale locale, String s, List<String> asTyped) {
  final marks = <String, String>{};
  var i = 0;
  for (final t in asTyped) {
    if (t.isEmpty || !s.contains(t)) continue;
    // Private-use code points: untouched by toUpperCase and never in user text we display.
    final token = '\u{F0000}${i++}\u{F0001}';
    marks[token] = t;
    s = s.replaceAll(t, token);
  }
  s = upperFor(locale, s);
  marks.forEach((token, t) => s = s.replaceAll(token, t));
  return s;
}
