// Arena component rules (Brand ARENA_CREWS_V1_2 §1, §9 acceptance 1–2): volt marks only "you";
// every board bar ends in an amber par tick; the Crew Goal meter is ink, never volt or amber.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_next/design_system/arena_components.dart';
import 'package:project_next/design_system/level_theme.dart';
import 'package:project_next/l10n/gen/app_localizations.dart';

Widget _app(Widget child, Brightness b) => MaterialApp(
  locale: const Locale('tr'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  theme: levelTheme(b, const Locale('tr')),
  home: Scaffold(body: SizedBox(width: 300, child: child)),
);

// Pist draws lanes as ColoredBox; older bars use Container decorations. Read both.
Set<Color> _fills(WidgetTester t) => {
  ...t
      .widgetList<Container>(find.byType(Container))
      .map((c) => (c.decoration as BoxDecoration?)?.color)
      .whereType<Color>(),
  ...t.widgetList<ColoredBox>(find.byType(ColoredBox)).map((c) => c.color),
};

void main() {
  for (final b in Brightness.values) {
    final c = b == Brightness.dark ? LevelColors.dark : LevelColors.light;

    testWidgets('board bar: volt only for you, amber tick always (${b.name})', (
      t,
    ) async {
      await t.pumpWidget(_app(const LvBoardBar(fraction: 0.5), b));
      final others = _fills(t);
      expect(others, contains(c.par));
      expect(others, isNot(contains(c.brandPrimary)));
      await t.pumpWidget(_app(const LvBoardBar(fraction: 0.5, me: true), b));
      expect(_fills(t), containsAll([c.brandPrimary, c.par]));
    });

    testWidgets('Crew Goal meter is ink: no volt, no amber (${b.name})', (
      t,
    ) async {
      await t.pumpWidget(_app(const LvCrewGoalMeter(fraction: 0.7), b));
      final fills = _fills(t);
      expect(fills, contains(c.inkPrimary));
      expect(fills, isNot(contains(c.par)));
      // Light's brand accent is ink itself; only dark has a distinct volt to keep out.
      if (c.brandPrimary != c.inkPrimary) {
        expect(fills, isNot(contains(c.brandPrimary)));
      }
    });
  }

  testWidgets('markers always carry text; par markers use the par container', (
    t,
  ) async {
    await t.pumpWidget(
      _app(
        const LvMarkerChip(label: 'Başlangıç hedefi', tone: MarkerTone.par),
        Brightness.dark,
      ),
    );
    expect(find.text('Başlangıç hedefi'), findsOneWidget);
    expect(_fills(t), contains(LevelColors.dark.parContainer));
  });

  testWidgets('metric values use locale digits and units', (t) async {
    late String steps, km;
    await t.pumpWidget(
      _app(
        Builder(
          builder: (context) {
            final l = AppLocalizations.of(context);
            steps = metricValue(l, 'tr', 'steps', 39300);
            km = metricValue(l, 'tr', 'km', 4.25);
            return const SizedBox();
          },
        ),
        Brightness.dark,
      ),
    );
    expect(steps, contains('39.300'));
    expect(km, contains('4,3'));
  });
}
