// D-030 tie display (governance): when two board rows round to the same displayed % but the engine values differ,
// those rows show one decimal so the ranking stays truthful ("27.3%" over "27.1%"). Equal engine values keep the
// plain % and the shared rank.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_next/design_system/arena_components.dart' show boardPercents;
import 'package:project_next/design_system/level_theme.dart';
import 'package:project_next/design_system/pist_components.dart' show LvLaneBoard;
import 'package:project_next/features/challenge.dart' show BoardRow;
import 'package:project_next/l10n/gen/app_localizations.dart';

void main() {
  test('distinct values that round alike get one decimal; others stay whole', () {
    expect(boardPercents('en', [0.273, 0.271, 0.255, 0.167]), ['27.3%', '27.1%', '26%', '17%']);
  });

  test('tr uses its own separator', () {
    final out = boardPercents('tr', [0.273, 0.271]);
    expect(out[0], contains('27,3'));
    expect(out[1], contains('27,1'));
    expect(out[0], isNot(contains('27.3')));
  });

  test('equal engine values keep the plain % (the shared rank shows the tie)', () {
    expect(boardPercents('en', [1.0, 1.0, 1.0]), ['100%', '100%', '100%']);
    expect(boardPercents('en', [0.27, 0.27, 0.26]), ['27%', '27%', '26%']);
  });

  test('an equal pair next to a near value: all three read truthfully', () {
    expect(boardPercents('en', [0.273, 0.273, 0.271]), ['27.3%', '27.3%', '27.1%']);
  });

  test('values that still match at one decimal get two', () {
    expect(boardPercents('en', [0.2734, 0.2731]), ['27.34%', '27.31%']);
  });

  test('values above 100% clamp like pct()', () {
    expect(boardPercents('en', [1.2, 1.0]), ['100%', '100%']);
  });

  for (final (lang, scale) in [('en', 1.0), ('tr', 1.0), ('en', 3.1), ('tr', 3.1)]) {
    testWidgets('board rows show the decimals without overflow ($lang, text ×$scale)', (t) async {
      t.view.physicalSize = const Size(440 * 3, 956 * 3);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      final fr = [0.273, 0.271];
      final texts = boardPercents(lang, fr);
      await t.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            locale: Locale(lang),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: levelTheme(Brightness.dark, Locale(lang)),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: Scaffold(
              body: SingleChildScrollView(
                child: LvLaneBoard(
                  lanes: [
                    for (var i = 0; i < 2; i++)
                      BoardRow(
                        c: const {},
                        e: {'display_name': 'Member $i', 'rank_group': i + 1, 'completion': fr[i]},
                        pctText: texts[i],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await t.pump();
      expect(find.textContaining(lang == 'tr' ? '27,3' : '27.3'), findsOneWidget);
      expect(find.textContaining(lang == 'tr' ? '27,1' : '27.1'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
