import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/api.dart';
import 'core/env.dart' show checkConfig;
import 'dev/gps_harness.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // T-2: a release build with a bad flavor config (no https API, DEV stub) stops here.
  checkConfig();
  // DEV ONLY: D-076 engineering harness for the CoreLocation channel (never in a normal build).
  if (devGpsHarness) return runApp(const GpsHarnessApp());
  final container = ProviderContainer();
  await container.read(sessionProvider.notifier).restore();
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const ProjectNextApp(),
    ),
  );
}
