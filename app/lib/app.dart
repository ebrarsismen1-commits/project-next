import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/api.dart';
import 'design_system/level_theme.dart';
import 'design_system/chrome.dart';
import 'design_system/icons.dart';
import 'design_system/widgets.dart' show LvBanner;
import 'features/arena.dart';
import 'features/challenge.dart';
import 'features/crew.dart';
import 'features/fuel.dart';
import 'features/home.dart';
import 'features/onboarding.dart';
import 'features/onboarding_profile.dart';
import 'features/profile.dart';
import 'features/record.dart';
import 'features/track.dart';
import 'l10n/gen/app_localizations.dart';

/// Optional locale override for screenshots (e.g. --dart-define=LOCALE=tr).
const _forcedLocale = String.fromEnvironment('LOCALE');

/// Brand A-4: Arabic has no translated copy yet, so a release build doesn't offer it unless a build opts in
/// with --dart-define=ENABLE_AR=true (after the copywriter delivers). Debug/profile keep it for RTL checks.
const _enableAr = bool.fromEnvironment('ENABLE_AR');
List<Locale> get shippedLocales => kReleaseMode && !_enableAr
    ? AppLocalizations.supportedLocales
          .where((l) => l.languageCode != 'ar')
          .toList()
    : AppLocalizations.supportedLocales;

/// "en_GB" / "en-GB" / "tr" → Locale (the screenshot override can carry a region).
Locale parseLocale(String s) {
  final p = s.split(RegExp('[_-]'));
  return p.length > 1 ? Locale(p[0], p[1]) : Locale(p[0]);
}

/// D-078 (EU launch): the UI language is one we ship, but dates and numbers follow the device's region, so an
/// English UI on a UK phone reads "Sunday 29 November", "25 Nov – 8 Dec". The first device language we ship wins,
/// with its region; an unsupported language falls back to English (never to the first supported locale).
Locale resolveAppLocale(List<Locale>? device, Iterable<Locale> supported) {
  final langs = {for (final l in supported) l.languageCode};
  for (final d in device ?? const <Locale>[]) {
    if (langs.contains(d.languageCode)) {
      return d.countryCode == null
          ? Locale(d.languageCode)
          : Locale(d.languageCode, d.countryCode);
    }
  }
  return const Locale('en');
}

const _onboarding = {
  '/welcome',
  '/sign-in',
  '/region',
  '/age',
  '/under16',
  '/under18-us',
};

/// Where a session may be: signed out → welcome flow; consents → S-014; unfinished onboarding →
/// S-015..S-018 (quitting resumes there); otherwise the app. Pure, so it is unit-tested.
String? routeGuard(SessionState s, String loc) {
  if (!s.signedIn) return _onboarding.contains(loc) ? null : '/welcome';
  if (s.pendingPurge != null) return loc == '/restore' ? null : '/restore';
  if (!s.consentsDone) return loc == '/consents' ? null : '/consents';
  if (!s.onboardingDone) {
    return onboardingProfileRoutes.contains(loc) ? null : '/about';
  }
  if (_onboarding.contains(loc) || loc == '/consents') return '/home';
  return null;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);
  return GoRouter(
    initialLocation: '/home',
    refreshListenable: refresh,
    redirect: (context, state) =>
        routeGuard(ref.read(sessionProvider), state.matchedLocation),
    routes: [
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: '/sign-in', builder: (_, _) => const SignInScreen()),
      GoRoute(path: '/region', builder: (_, _) => const RegionScreen()),
      GoRoute(path: '/age', builder: (_, _) => const AgeGateScreen()),
      GoRoute(path: '/under16', builder: (_, _) => const Under16Screen()),
      // D-081: a US account needs 18+.
      GoRoute(
        path: '/under18-us',
        builder: (_, _) => const Under16Screen(us: true),
      ),
      GoRoute(path: '/consents', builder: (_, _) => const ConsentScreen()),
      GoRoute(path: '/restore', builder: (_, _) => const RestoreScreen()),
      GoRoute(path: '/about', builder: (_, _) => const AboutScreen()),
      GoRoute(path: '/activities', builder: (_, _) => const ActivitiesScreen()),
      GoRoute(
        path: '/health-intro',
        builder: (_, _) => const HealthIntroScreen(),
      ),
      GoRoute(path: '/par-intro', builder: (_, _) => const ParIntroScreen()),
      // Deletion (S-531 → S-536) is a focused task outside the tab shell (Brand P1-6).
      GoRoute(path: '/delete', builder: (_, _) => const DeleteAccountScreen()),
      // Arena focused flows: full screen, no tab bar (Brand §3, §4, §6).
      GoRoute(
        path: '/arena/create',
        builder: (_, s) =>
            CreateChallengeScreen(crewId: s.uri.queryParameters['crew']),
      ),
      GoRoute(
        path: '/arena/join/:id',
        builder: (_, s) => JoinChallengeScreen(id: s.pathParameters['id']!),
      ),
      // D-076 live recording: a focused full-screen flow outside the tab shell (Brand GPS_RECORDING §1).
      GoRoute(path: '/record', builder: (_, _) => const RecordScreen()),
      GoRoute(
        path: '/crew/create',
        builder: (_, _) => const CrewCreateScreen(),
      ),
      GoRoute(
        path: '/crew/join',
        builder: (_, s) => CrewJoinScreen(code: s.uri.queryParameters['code']),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _TabShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/arena',
                builder: (_, _) => const ArenaScreen(),
                routes: [
                  GoRoute(
                    path: 'challenge/:id',
                    builder: (_, s) =>
                        ChallengeDetailScreen(id: s.pathParameters['id']!),
                  ),
                ],
              ),
              GoRoute(
                path: '/crew/:id',
                builder: (_, s) =>
                    CrewDetailScreen(id: s.pathParameters['id']!),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/track', builder: (_, _) => const TrackScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/fuel', builder: (_, _) => const FuelScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, _) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'consents',
                    builder: (_, _) => const ConsentsSettingsScreen(),
                  ),
                  GoRoute(
                    path: 'export',
                    builder: (_, _) => const ExportScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

/// LvTabScaffold: 5 tabs, labels always shown, bar text clamped to 1.3×.
class _TabShell extends StatelessWidget {
  const _TabShell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final tabs = [
      (LvIcons.homeOutline, LvIcons.home, l.tabHome),
      (LvIcons.challengeOutline, LvIcons.challenge, l.tabArena),
      (LvIcons.trackOutline, LvIcons.sportRun, l.tabTrack),
      (LvIcons.fuelOutline, LvIcons.fuel, l.tabFuel),
      (LvIcons.profileOutline, LvIcons.profile, l.tabProfile),
    ];
    return Scaffold(
      body: shell,
      // v1.2: bar on `bg` with a top hairline; selected = neutral pill, never volt (Fuel shares it).
      bottomNavigationBar: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: Theme.of(context).dividerTheme.color!),
            ),
          ),
          child: LvNavBar(
            selectedIndex: shell.currentIndex,
            onDestinationSelected: (i) =>
                shell.goBranch(i, initialLocation: i == shell.currentIndex),
            destinations: [
              for (final (outline, filled, label) in tabs)
                LvNavDestination(
                  icon: LvIcon(outline),
                  selectedIcon: LvIcon(filled),
                  label: label,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProjectNextApp extends ConsumerWidget {
  const ProjectNextApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final forced = _forcedLocale.isEmpty ? null : parseLocale(_forcedLocale);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (c) => AppLocalizations.of(c).homeTitle,
      routerConfig: router,
      locale: forced,
      supportedLocales: shippedLocales,
      localeListResolutionCallback: resolveAppLocale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        final locale = Localizations.localeOf(context);
        final b = MediaQuery.platformBrightnessOf(context);
        // Status bar icons follow the theme (dark-first, v1.2).
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: b == Brightness.dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: Theme(
            data: levelTheme(b, locale),
            child: ConnectingBanner(child: child!),
          ),
        );
      },
    );
  }
}

/// T-15: while any request has waited more than a moment (a server waking up), a calm sync banner sits at the top.
/// Never an error and never a sign-out; it goes away when the request finishes.
class ConnectingBanner extends StatelessWidget {
  const ConnectingBanner({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: slowRequests,
    builder: (context, n, _) => Stack(
      children: [
        child,
        if (n > 0)
          PositionedDirectional(
            top: 0,
            start: 0,
            end: 0,
            child: SafeArea(
              bottom: false,
              child: Material(
                type: MaterialType.transparency,
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: LevelSpace.gutter,
                    vertical: LevelSpace.s8,
                  ),
                  child: Semantics(
                    liveRegion: true,
                    child: LvBanner.sync(
                      key: const Key('connectingBanner'),
                      message: AppLocalizations.of(context).connectingServer,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
