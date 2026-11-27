// D-073 G-7: a manual log the server turns away for the daily limit is never dropped silently. The form
// keeps its input, the limit copy shows at the top, the entry stays on the phone as "Not synced", and it is
// retried after local midnight with the same idempotency key.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_next/core/api.dart';
import 'package:project_next/core/pending_logs.dart';
import 'package:project_next/design_system/level_theme.dart';
import 'package:project_next/features/track.dart' show LogActivitySheet;
import 'package:project_next/l10n/gen/app_localizations.dart';

class FakeApi extends Api {
  FakeApi(this.answer) : super('t');

  /// Returns null to accept, or an error code to throw as an ApiError.
  String? Function(Object? body) answer;
  final calls = <(Object?, Map<String, String>?)>[];

  @override
  Future<dynamic> post(
    String path, [
    Object? body,
    Map<String, String>? headers,
  ]) async {
    calls.add((body, headers));
    final code = answer(body);
    if (code != null) {
      throw ApiError(code == 'daily_limit_reached' ? 429 : 422, code);
    }
    return {'id': 'x'};
  }
}

Widget _app(Widget child, FakeApi api, MemoryPendingLogStore store) =>
    ProviderScope(
      overrides: [
        apiProvider.overrideWithValue(api),
        pendingLogStoreProvider.overrideWithValue(store),
      ],
      child: MaterialApp(
        locale: const Locale('tr'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: levelTheme(Brightness.dark, const Locale('tr')),
        home: Scaffold(body: child),
      ),
    );

List _stored(MemoryPendingLogStore s) =>
    s.value == null ? const [] : jsonDecode(s.value!) as List;

void main() {
  testWidgets(
    'a daily-limit reject keeps the input, shows the limit copy and keeps the entry',
    (t) async {
      t.view.physicalSize = const Size(390 * 3, 1600 * 3);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      final api = FakeApi((_) => 'daily_limit_reached');
      final store = MemoryPendingLogStore();
      await t.pumpWidget(_app(const LogActivitySheet(), api, store));
      await t.pumpAndSettle();
      final l = lookupAppLocalizations(const Locale('tr'));

      await t.tap(find.byTooltip('+').first); // 30 → 35 min
      await t.pump();
      await t.tap(find.byKey(const Key('saveActivity')));
      await t.pumpAndSettle();

      expect(find.text(l.logLimitCreate), findsOneWidget);
      expect(find.text(l.logNotSyncedBadge), findsOneWidget);
      expect(
        find.textContaining('35'),
        findsWidgets,
      ); // the form kept its input
      expect(
        find.byKey(const Key('saveActivity')),
        findsOneWidget,
      ); // the sheet is still open
      expect(_stored(store), hasLength(1));
      final key = api.calls.single.$2!['Idempotency-Key'];
      expect(key, isNotEmpty);

      // Saving again keeps one entry and reuses the same key (no duplicate later).
      await t.tap(find.byKey(const Key('saveActivity')));
      await t.pumpAndSettle();
      expect(_stored(store), hasLength(1));
      expect(api.calls.map((c) => c.$2!['Idempotency-Key']).toSet(), {key});
    },
  );

  test('retryDue sends due entries once with their key, and never drops one silently', () async {
    final store = MemoryPendingLogStore();
    final api = FakeApi((_) => null);
    final c = ProviderContainer(
      overrides: [pendingLogStoreProvider.overrideWithValue(store)],
    );
    addTearDown(c.dispose);
    final logs = c.read(pendingLogsProvider.notifier);
    final yesterday = DateTime(2026, 11, 27, 22);
    final today = DateTime(2026, 11, 28, 0, 5);
    await logs.keep('due', {
      'activity_type': 'running',
      'started_at': 's',
      'ended_at': 'e',
    }, yesterday);
    await logs.keep('fresh', {
      'activity_type': 'walking',
      'started_at': 's',
      'ended_at': 'e',
    }, today);

    expect(await logs.retryDue(api, today), 1);
    expect(api.calls.single.$2, {'Idempotency-Key': 'due'});
    expect(
      [for (final p in await c.read(pendingLogsProvider.future)) p.key],
      ['fresh'],
    );

    // Rejected again: kept, retry moves to the next day. Any other error: kept as it is.
    final tomorrow = today.add(const Duration(days: 1));
    api.answer = (_) => 'daily_limit_reached';
    expect(await logs.retryDue(api, tomorrow), 0);
    expect(
      (await c.read(pendingLogsProvider.future)).single.rejectedOn,
      '2026-11-29',
    );
    api.answer = (_) => 'backdate_limit_exceeded';
    expect(await logs.retryDue(api, tomorrow.add(const Duration(days: 1))), 0);
    expect(await c.read(pendingLogsProvider.future), hasLength(1));
  });
}
