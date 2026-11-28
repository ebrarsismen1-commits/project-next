// Pist review round 1: P1-2 (AX3+ Fuel day header, Track week rows follow Dynamic Type to 2×) and P2-1
// (the % sign is ink.secondary, never volt).
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_next/design_system/arena_components.dart'
    show LvMegaPercent;
import 'package:project_next/design_system/level_theme.dart';
import 'package:project_next/design_system/pist_components.dart';
import 'package:project_next/design_system/level_components.dart'
    show WeekDayValue;
import 'package:project_next/l10n/gen/app_localizations.dart';

Widget _app(Widget child, {double scale = 1}) => MaterialApp(
  locale: const Locale('tr'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  theme: levelTheme(Brightness.dark, const Locale('tr')),
  home: MediaQuery(
    data: MediaQueryData(
      textScaler: TextScaler.linear(scale),
      disableAnimations: true,
    ),
    child: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

final _sat = DateTime(2026, 11, 28);
final _strip = LvDayStrip(
  days: [for (var i = 6; i >= 0; i--) _sat.subtract(Duration(days: i))],
  selected: _sat,
  today: _sat,
  onSelect: (_) {},
);

void main() {
  testWidgets('Fuel strip: 7 cells at 1×, one day header at AX3+', (t) async {
    await t.pumpWidget(_app(_strip));
    expect(find.byType(InkWell), findsNWidgets(7));
    await t.pumpWidget(_app(_strip, scale: 3.1));
    expect(find.byType(InkWell), findsNothing);
    expect(find.text('28 Kasım Cumartesi'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('Track week rows scale to 2× (no 1.5× cap)', (t) async {
    final week = LvLaneWeek(
      days: [
        for (var i = 0; i < 7; i++)
          WeekDayValue(
            date: DateTime(2026, 11, 23 + i),
            value: 5000,
            isToday: i == 5,
            isFuture: i == 6,
          ),
      ],
      semanticFor: (d) => '${d.value}',
      scale: 10000,
      rows: true,
    );
    await t.pumpWidget(_app(week, scale: 3.1));
    final pzt = t.renderObject<RenderParagraph>(find.text('PZT'));
    expect(pzt.textScaler.scale(1), 2.0);
    expect(t.takeException(), isNull);
  });

  testWidgets('% sign is ink.secondary in dark (never volt)', (t) async {
    await t.pumpWidget(_app(const LvMegaPercent(text: '%37')));
    final rich = t.widget<Text>(find.byType(Text).first).textSpan! as TextSpan;
    final sign = rich.children!.cast<TextSpan>().firstWhere(
      (s) => s.text == '%',
    );
    expect(sign.style!.color, LevelColors.dark.inkSecondary);
    expect(sign.style!.color, isNot(LevelColors.dark.brandPrimary));
  });
}
