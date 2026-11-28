// Pist §4 loading: skeleton lanes are 2 px lines in row shape, one "loading" label, and no motion under
// Reduce Motion.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_next/design_system/level_theme.dart';
import 'package:project_next/design_system/pist_components.dart';
import 'package:project_next/l10n/gen/app_localizations.dart';

Widget _app(Widget child, {bool still = false}) => MaterialApp(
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
    data: MediaQueryData(disableAnimations: still),
    child: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

void main() {
  testWidgets('skeleton: 2 px lines, one loading label', (t) async {
    await t.pumpWidget(_app(const LvSkeleton(rows: 3)));
    await t.pump(const Duration(milliseconds: 300));
    final lines = t
        .widgetList<SizedBox>(find.byType(SizedBox))
        .where((b) => b.height == 2);
    expect(lines.length, 6);
    expect(find.bySemanticsLabel('Yükleniyor'), findsOneWidget);
  });

  testWidgets('skeleton: no shimmer under Reduce Motion', (t) async {
    await t.pumpWidget(_app(const LvSkeleton(rows: 2), still: true));
    Color first() => t
        .widgetList<ColoredBox>(find.byType(ColoredBox))
        .last
        .color;
    final a = first();
    await t.pump(const Duration(milliseconds: 700));
    expect(first(), a);
    expect(a, LevelColors.dark.skeleton);
    expect(t.hasRunningAnimations, isFalse);
  });
}
