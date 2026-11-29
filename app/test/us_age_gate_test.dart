// D-081 (Founder: "ABD'de 18+"): a US sign-up under 18 answers 403 age_gate_failed_region; the app shows the
// S-012 layout with US copy (en, tr; ar falls back to en). Signed out, so the route guard must allow it.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:project_next/app.dart' show routeGuard;
import 'package:project_next/core/api.dart' show SessionState;
import 'package:project_next/design_system/level_theme.dart';
import 'package:project_next/features/onboarding.dart' show Under16Screen, ageGateRefusalRoute;
import 'package:project_next/l10n/gen/app_localizations.dart';

Widget _app(String lang, String start) {
  final router = GoRouter(
    initialLocation: start,
    redirect: (_, s) => routeGuard(const SessionState(), s.matchedLocation),
    routes: [
      GoRoute(path: '/welcome', builder: (_, _) => const Scaffold(body: Text('welcome'))),
      GoRoute(path: '/under16', builder: (_, _) => const Under16Screen()),
      GoRoute(path: '/under18-us', builder: (_, _) => const Under16Screen(us: true)),
    ],
  );
  return ProviderScope(
    child: MaterialApp.router(
      routerConfig: router,
      locale: Locale(lang),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: levelTheme(Brightness.dark, Locale(lang)),
    ),
  );
}

void main() {
  test('refusal codes map to their screens', () {
    expect(ageGateRefusalRoute('age_gate_failed'), '/under16');
    expect(ageGateRefusalRoute('age_gate_failed_region'), '/under18-us');
    expect(ageGateRefusalRoute('validation_failed'), isNull);
  });

  test('signed out, the route guard allows the US refusal screen', () {
    expect(routeGuard(const SessionState(), '/under18-us'), isNull);
  });

  for (final (lang, body) in [
    ('en', 'You must be 18 or older to use this app in the United States.'),
    ('tr', "Amerika Birleşik Devletleri'nde bu uygulamayı kullanmak için 18 yaşında"),
    ('ar', 'You must be 18 or older to use this app in the United States.'),
  ]) {
    testWidgets('US refusal shows US copy, no guardian step, Back to Welcome ($lang)', (t) async {
      await t.pumpWidget(_app(lang, '/under18-us'));
      await t.pumpAndSettle();
      final l = lookupAppLocalizations(Locale(lang));
      expect(find.textContaining(body), findsOneWidget);
      expect(find.text(l.under16Title), findsOneWidget);
      expect(find.textContaining(l.under16Body), findsNothing);
      expect(find.textContaining(l.guardianTitle), findsNothing);
      await t.tap(find.text(l.actionBack));
      await t.pumpAndSettle();
      expect(find.text('welcome'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('the 16+ screen keeps its own copy', (t) async {
    await t.pumpWidget(_app('en', '/under16'));
    await t.pumpAndSettle();
    final l = lookupAppLocalizations(const Locale('en'));
    expect(find.textContaining(l.under16Body), findsOneWidget);
    expect(find.textContaining('United States'), findsNothing);
  });
}
