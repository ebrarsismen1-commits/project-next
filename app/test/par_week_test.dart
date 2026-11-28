// Governance ruling (Pist flag (a)): the par week is the server's week, the same in every language. Home
// uses `/home/summary.week_start`, never MaterialLocalizations.firstDayOfWeekIndex, so an `ar` phone (whose
// locale week starts on Saturday) on a Saturday shows the same week and % as `tr`.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_next/core/api.dart';
import 'package:project_next/design_system/level_components.dart';
import 'package:project_next/design_system/level_theme.dart';
import 'package:project_next/features/home.dart';
import 'package:project_next/l10n/gen/app_localizations.dart';

/// Serves a server week (ISO Monday start) around the real today, 5,000 steps a day so far, par 55,500.
class _WeekApi extends Api {
  _WeekApi() : super('t');
  final fromDates = <String>[];
  DateTime get today {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  DateTime get monday => today.subtract(Duration(days: today.weekday - 1));

  @override
  Future<dynamic> get(String path, [Map<String, dynamic>? q]) async {
    switch (path) {
      case '/home/summary':
        return <String, dynamic>{
          'local_date': isoDate(today),
          'week_start': isoDate(monday),
          'week_end': isoDate(monday.add(const Duration(days: 6))),
          'track': {'steps': 5000, 'active_minutes': 0},
          'fuel': null,
          'xp': {'total': 0, 'level': 1, 'today_behaviour': 0},
          'typical_daily_steps': 5000,
          'steps_history_days': 28,
          'calibration_days': 4,
          'steps_par_week': 55500,
          'par_days_left': null,
          'active_days_7d': 0,
          'arena': {'available': false},
        };
      case '/track/daily-summary':
        fromDates.add(q!['from_date'] as String);
        final from = DateTime.parse(q['from_date'] as String);
        return [
          for (
            var d = from;
            !d.isAfter(today);
            d = d.add(const Duration(days: 1))
          )
            {'local_date': isoDate(d), 'steps': 5000, 'active_minutes': 30},
        ];
      case '/progression/xp':
        return {'ledger': <Map>[], 'total': 0, 'level': 1};
      case '/me':
        return {'display_name': 'Deniz Yıldız'};
    }
    return <String, dynamic>{};
  }
}

Widget _app(Locale locale, Api api) => ProviderScope(
  overrides: [apiProvider.overrideWithValue(api)],
  child: MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: levelTheme(Brightness.dark, locale),
    home: const HomeScreen(),
  ),
);

Future<(double, String)> _hero(WidgetTester t, Locale locale) async {
  final api = _WeekApi();
  await t.pumpWidget(_app(locale, api));
  await t.pumpAndSettle();
  final hero = t.widget<LvParHero>(find.byType(LvParHero));
  expect(
    api.fromDates.single,
    isoDate(api.monday),
    reason: '$locale asks for the server week',
  );
  return (hero.fraction, isoDate(api.monday));
}

void main() {
  test('weekDays: a Saturday sits inside the Monday-started server week', () {
    final sat = DateTime(2026, 11, 28);
    final mon = parWeekStart({'week_start': '2026-11-23'}, sat);
    expect(mon, DateTime(2026, 11, 23));
    final days = weekDays(
      [
        for (var i = 0; i < 6; i++)
          {'local_date': isoDate(mon.add(Duration(days: i))), 'steps': 5000},
      ],
      mon,
      now: sat,
    );
    expect(days.first.date, DateTime(2026, 11, 23));
    expect(days.last.date, DateTime(2026, 11, 29));
    expect(days.indexWhere((d) => d.isToday), 5);
    expect(days.fold<double>(0, (s, d) => s + d.value), 30000);
    // Without the field (older server) the fallback is the same ISO Monday rule, not the locale.
    expect(parWeekStart(const {}, sat), DateTime(2026, 11, 23));
  });

  testWidgets('ar and tr show the same par week and % on Home', (t) async {
    t.view.physicalSize = const Size(440 * 3, 956 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final tr = await _hero(t, const Locale('tr'));
    final ar = await _hero(t, const Locale('ar'));
    expect(ar, tr);
    final n = DateTime.now()
        .weekday; // days so far in the server week, today included
    expect(tr.$1, closeTo(5000 * n / 55500, 1e-9));
  });
}
