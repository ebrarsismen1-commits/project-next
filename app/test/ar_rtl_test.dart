// Brand (ISO-week ruling + AR_COPYWRITER_LIST §3): the par week is the server's ISO week (Mon–Sun) in every
// locale and RTL only mirrors it; the test-only ar placeholders keep English in order (LRI…PDI) and the
// hero progress line is language-neutral.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:project_next/design_system/level_components.dart';
import 'package:project_next/design_system/level_theme.dart';
import 'package:project_next/l10n/gen/app_localizations.dart';

Future<void> _loadFonts() async {
  for (final (family, files) in [
    ('IBMPlexSans', ['Regular', 'Medium', 'SemiBold', 'Bold']),
    ('IBMPlexSansArabic', ['Regular', 'Medium', 'SemiBold', 'Bold']),
  ]) {
    final loader = FontLoader(family);
    for (final f in files) {
      final bytes = File('assets/fonts/$family-$f.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }
  final bs = FontLoader('BigShouldersDisplay')
    ..addFont(
      Future.value(
        ByteData.view(
          File('assets/fonts/BigShouldersDisplay-Variable.ttf')
              .readAsBytesSync()
              .buffer,
        ),
      ),
    );
  await bs.load();
}

void main() {
  setUpAll(_loadFonts);

  test(
    'ar placeholders: hero progress is neutral, the rest is isolated English',
    () {
      final ar = lookupAppLocalizations(const Locale('ar'));
      final en = lookupAppLocalizations(const Locale('en'));
      expect(ar.homeHeroProgress('A', 'B'), '\u2068A\u2069 / \u2068B\u2069');
      expect(ar.homeHeroProgress('A', 'B'), isNot(contains('of')));
      expect(ar.homeHeroDaysLeft(6), '\u2066${en.homeHeroDaysLeft(6)}\u2069');
      expect(ar.boardHowScored, '\u2066${en.boardHowScored}\u2069');
    },
  );

  testWidgets('golden ar_iso_monday_mirrored: Monday is the rightmost column', (
    t,
  ) async {
    t.view.physicalSize = const Size(400 * 2, 160 * 2);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    const locale = Locale('ar', 'SA');
    // The server week: Mon 23 … Sun 29 Nov 2026, today Saturday 28.
    final days = [
      for (var i = 0; i < 7; i++)
        WeekDayValue(
          date: DateTime(2026, 11, 23 + i),
          value: i < 6 ? 6000.0 + 500 * i : 0,
          isToday: i == 5,
          isFuture: i == 6,
        ),
    ];
    await t.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: levelTheme(Brightness.dark, locale),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: LvWeekChart(
              days: days,
              semanticFor: (d) => '${d.value}',
              reference: const WeekReference(WeekReferenceKind.par, 7930),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final mon = DateFormat.E('ar').format(DateTime(2026, 11, 23));
    final sun = DateFormat.E('ar').format(DateTime(2026, 11, 29));
    final monX = t.getCenter(find.text(mon)).dx;
    final sunX = t.getCenter(find.text(sun)).dx;
    expect(monX, greaterThan(sunX), reason: 'RTL mirrors the ISO week');
    expect(t.takeException(), isNull);
    await expectLater(
      find.byType(LvWeekChart),
      matchesGoldenFile('goldens/week__ar_iso_monday_mirrored.png'),
    );
  });
}
