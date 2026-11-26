import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/api.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final container = ProviderContainer();
  await container.read(sessionProvider.notifier).restore();
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const ProjectNextApp(),
    ),
  );
}
