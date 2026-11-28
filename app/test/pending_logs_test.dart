// D-073 G-7: a manual log the server turns away for the daily limit is never dropped silently. The form
// keeps its input, the limit copy shows at the top, the entry stays on the phone as "Not synced", and it is
// retried after local midnight with the same idempotency key.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_next/core/api.dart';
import 'package:project_next/core/device_timezone.dart';
import 'package:project_next/core/pending_logs.dart';
import 'package:project_next/design_system/level_components.dart'
    show LvNotSyncedBadge;
import 'package:project_next/design_system/icons.dart';
import 'package:project_next/design_system/level_theme.dart';
import 'package:project_next/features/track.dart' show LogActivitySheet;
import 'package:project_next/l10n/gen/app_localizations.dart';

class FakeApi extends Api {
  FakeApi(this.answer) : super('t');

  /// Returns null to accept, or an error code to throw as an ApiError.
  String? Function(Object? body) answer;
  final calls = <(Object?, Map<String, String>?)>[];

  @override
  Future<dynamic> get(String path, [Map<String, dynamic>? q]) async =>
      path == '/track/config'
      ? {'backdate_hours': 48}
      : throw ApiError(404, 'not_found');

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
        currentUserIdProvider.overrideWithValue('u1'),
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
      const device = MethodChannel('project_next/device');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(device, (_) async => 'Asia/Tokyo');
      addTearDown(() {
        messenger.setMockMethodCallHandler(device, null);
        resetDeviceTimezoneForTest();
      });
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
      // Expiry = start + backdate_hours from /track/config, so the entry can turn "too old" on time.
      final kept = _stored(store).single as Map;
      final start = DateTime.parse(
        (kept['body'] as Map)['started_at'] as String,
      );
      expect(
        DateTime.parse(kept['expires_at'] as String),
        start.add(const Duration(hours: 48)),
      );
      final key = api.calls.single.$2!['Idempotency-Key'];
      expect(
        (api.calls.single.$1 as Map)['timezone'],
        'Asia/Tokyo',
      ); // the phone's zone, not a literal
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
      overrides: [
        pendingLogStoreProvider.overrideWithValue(store),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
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

  test('an entry past the backdate window becomes "too old": never retried, never deleted', () async {
    final store = MemoryPendingLogStore();
    final api = FakeApi((_) => null);
    final c = ProviderContainer(
      overrides: [
        pendingLogStoreProvider.overrideWithValue(store),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    );
    addTearDown(c.dispose);
    final logs = c.read(pendingLogsProvider.notifier);
    final rejected = DateTime(2026, 11, 27, 22);
    final body = {
      'activity_type': 'running',
      'started_at': 's',
      'ended_at': 'e',
    };
    // Expires 23:30 the same evening (start + backdate_hours from /track/config).
    await logs.keep(
      'old',
      body,
      rejected,
      expiresAt: DateTime(2026, 11, 27, 23, 30),
    );
    final p = (await c.read(pendingLogsProvider.future)).single;
    expect(p.isTooOld(DateTime(2026, 11, 27, 23)), isFalse);
    expect(
      p.isTooOld(DateTime(2026, 11, 27, 23, 30)),
      isTrue,
    ); // switches before the midnight retry

    expect(await logs.retryDue(api, DateTime(2026, 11, 28, 0, 5)), 0);
    expect(api.calls, isEmpty); // no more retries
    expect(
      await c.read(pendingLogsProvider.future),
      hasLength(1),
    ); // kept until the user deletes it

    // Without a known expiry, the server's backdate answer flips it the same way.
    await logs.keep('unknown', body, rejected);
    api.answer = (_) => 'backdate_limit_exceeded';
    await logs.retryDue(api, DateTime(2026, 11, 28, 0, 5));
    final unknown = (await c.read(pendingLogsProvider.future))
        .firstWhere((p) => p.key == 'unknown');
    expect(unknown.isTooOld(DateTime(2026, 11, 28, 0, 5)), isTrue);
    await logs.retryDue(api, DateTime(2026, 11, 29, 0, 5));
    expect(api.calls, hasLength(1)); // not sent again
    await logs.remove('old');
    await logs.remove('unknown');
    expect(await c.read(pendingLogsProvider.future), isEmpty);
  });

  testWidgets(
    'a too-old entry shows "Eklenemedi", the too-old body and delete',
    (t) async {
      final l = lookupAppLocalizations(const Locale('tr'));
      await t.pumpWidget(
        _app(
          const LvNotSyncedBadge(tooOld: true),
          FakeApi((_) => null),
          MemoryPendingLogStore(),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text(l.logTooOldBadge), findsOneWidget);
      expect(find.text(l.logNotSyncedBadge), findsNothing);
      expect(
        find.byWidgetPredicate(
          (w) => w is LvIcon && w.icon == LvIcons.errorOutline,
        ),
        findsOneWidget,
      );
    },
  );

  test('sign out clears the phone\'s unsynced logs (never sent under the next account)', () async {
    final store = MemoryPendingLogStore();
    final c = ProviderContainer(
      overrides: [
        pendingLogStoreProvider.overrideWithValue(store),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    );
    addTearDown(c.dispose);
    await c.read(pendingLogsProvider.notifier).keep('k1', {
      'activity_type': 'RUN',
    }, DateTime(2026, 11, 28, 3));
    expect(_stored(store), hasLength(1));
    await c.read(pendingLogsProvider.notifier).clearForSignOut();
    expect(_stored(store), isEmpty);
    expect(await c.read(pendingLogsProvider.future), isEmpty);
  });

  test(
    'another account on this phone never sees or sends the entries',
    () async {
      final store = MemoryPendingLogStore();
      final a = ProviderContainer(
        overrides: [
          pendingLogStoreProvider.overrideWithValue(store),
          currentUserIdProvider.overrideWithValue('u1'),
        ],
      );
      addTearDown(a.dispose);
      await a.read(pendingLogsProvider.notifier).keep('k1', {
        'activity_type': 'RUN',
      }, DateTime(2026, 11, 27, 22));
      expect(_stored(store).single['owner'], 'u1');

      final b = ProviderContainer(
        overrides: [
          pendingLogStoreProvider.overrideWithValue(store),
          currentUserIdProvider.overrideWithValue('u2'),
        ],
      );
      addTearDown(b.dispose);
      expect(await b.read(pendingLogsProvider.future), isEmpty); // never shown
      final api = FakeApi((_) => null);
      // A day later the retry is due, but not for u2.
      expect(
        await b
            .read(pendingLogsProvider.notifier)
            .retryDue(api, DateTime(2026, 11, 28, 9)),
        0,
      );
      expect(api.calls, isEmpty); // never sent
      await b.read(pendingLogsProvider.notifier).clearForSignOut();
      expect(
        _stored(store),
        hasLength(1),
      ); // u2 leaving does not touch u1's entry
    },
  );

  test('a 401 forced sign-out keeps the entries for the same user', () async {
    final store = MemoryPendingLogStore();
    final c = ProviderContainer(
      overrides: [
        pendingLogStoreProvider.overrideWithValue(store),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    );
    addTearDown(c.dispose);
    await c.read(pendingLogsProvider.notifier).keep('k1', {
      'activity_type': 'RUN',
    }, DateTime(2026, 11, 27, 22));
    // What apiProvider does when re-auth fails: SessionController.signOut(), nothing else.
    await c.read(sessionProvider.notifier).signOut();
    expect(_stored(store), hasLength(1));

    final again = ProviderContainer(
      overrides: [
        pendingLogStoreProvider.overrideWithValue(store),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    );
    addTearDown(again.dispose);
    expect(await again.read(pendingLogsProvider.future), hasLength(1));
    final api = FakeApi((_) => null);
    expect(
      await again
          .read(pendingLogsProvider.notifier)
          .retryDue(api, DateTime(2026, 11, 28, 9)),
      1,
    );
    expect(api.calls, hasLength(1));
  });

  test('an entry saved before tagging (no owner) is never sent', () async {
    final store = MemoryPendingLogStore()
      ..value =
          '[{"key":"old","body":{"activity_type":"RUN"},"rejected_on":"2026-11-27"}]';
    final c = ProviderContainer(
      overrides: [
        pendingLogStoreProvider.overrideWithValue(store),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    );
    addTearDown(c.dispose);
    expect(await c.read(pendingLogsProvider.future), isEmpty);
    final api = FakeApi((_) => null);
    await c
        .read(pendingLogsProvider.notifier)
        .retryDue(api, DateTime(2026, 11, 28, 9));
    expect(api.calls, isEmpty);
  });
}
