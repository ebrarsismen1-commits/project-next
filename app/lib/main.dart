import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/api.dart';
import 'core/crash_log.dart';
import 'core/env.dart' show checkConfig;
import 'dev/gps_harness.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // T-2: a release build with a bad flavor config (no https API, DEV stub) stops here.
  checkConfig();
  // T-6: only with "Send crash reports" on (default off) are errors kept, scrubbed on the phone, and sent.
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    crashLog.record(details.exception, details.stack ?? StackTrace.empty);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    crashLog.record(error, stack);
    return false;
  };
  // DEV ONLY: D-076 engineering harness for the CoreLocation channel (never in a normal build).
  if (devGpsHarness) return runApp(const GpsHarnessApp());
  final container = ProviderContainer();
  await container.read(sessionProvider.notifier).restore();
  if (container.read(sessionProvider).signedIn) {
    // Fire and forget: a failed send keeps the entries for next time.
    crashLog
        .sendIfOptedIn(container.read(apiProvider))
        .catchError((_) => false);
  }
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const ProjectNextApp(),
    ),
  );
}
