import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/api.dart';
import 'dev/gps_harness.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
