// Dates follow the device region (Brand, D-078/D-079): an English UI on a UK device shows "Sunday 29 November" and
// "25 Nov – 8 Dec"; on a US device (the launch market) "Sunday, November 29" and "Nov 25 – Dec 8".
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:project_next/app.dart' show parseLocale, resolveAppLocale;
import 'package:project_next/features/arena.dart' show dateRange;
import 'package:project_next/l10n/gen/app_localizations.dart';

const _supported = [Locale('ar'), Locale('en'), Locale('tr')];

void main() {
  test('the device region is kept when its language ships', () {
    expect(resolveAppLocale([const Locale('en', 'GB')], _supported), const Locale('en', 'GB'));
    expect(resolveAppLocale([const Locale('tr', 'TR')], _supported), const Locale('tr', 'TR'));
    expect(resolveAppLocale([const Locale('en', 'IE')], _supported), const Locale('en', 'IE'));
  });

  test('an unsupported language falls back to English, never to the first supported locale', () {
    expect(resolveAppLocale([const Locale('de', 'DE')], _supported), const Locale('en'));
    expect(
      resolveAppLocale([const Locale('de', 'DE'), const Locale('tr', 'TR')], _supported),
      const Locale('tr', 'TR'),
    );
    expect(resolveAppLocale(null, _supported), const Locale('en'));
  });

  test('the screenshot override accepts a region', () {
    expect(parseLocale('en_GB'), const Locale('en', 'GB'));
    expect(parseLocale('tr'), const Locale('tr'));
  });

  testWidgets('UK dates: "Sunday 29 November" and "25 Nov – 8 Dec"', (t) async {
    late String home, range;
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('en', 'GB'),
        supportedLocales: const [Locale('en', 'GB'), ...AppLocalizations.supportedLocales],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(
          builder: (context) {
            final loc = Localizations.localeOf(context).toLanguageTag();
            home = DateFormat.MMMMEEEEd(loc).format(DateTime(2026, 11, 29));
            range = dateRange(context, '2026-11-25', '2026-12-08');
            return const SizedBox();
          },
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(home, 'Sunday 29 November');
    expect(range, '25 Nov – 8 Dec');
  });

  // D-079 (US launch): on a US device the same English UI reads the US forms.
  testWidgets('US dates: "Sunday, November 29" and "Nov 25 – Dec 8"', (t) async {
    late String home, range;
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('en', 'US'),
        supportedLocales: const [Locale('en', 'US'), ...AppLocalizations.supportedLocales],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Builder(
          builder: (context) {
            final loc = Localizations.localeOf(context).toLanguageTag();
            home = DateFormat.MMMMEEEEd(loc).format(DateTime(2026, 11, 29));
            range = dateRange(context, '2026-11-25', '2026-12-08');
            return const SizedBox();
          },
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(home, 'Sunday, November 29');
    expect(range, 'Nov 25 – Dec 8');
  });
}
