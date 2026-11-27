import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The phone's IANA timezone (e.g. "Europe/Istanbul"), read once from the platform: iOS
/// `TimeZone.current.identifier` (AppDelegate), Android `TimeZone.getDefault().id` (MainActivity).
/// No plugin needed. Falls back to "UTC" when the platform gives nothing usable.
const _channel = MethodChannel('project_next/device');
String? _cached;

final _iana = RegExp(r'^(UTC|[A-Za-z_]+(/[A-Za-z0-9_+\-]+)+)$');

Future<String> deviceTimezone() async {
  if (_cached != null) return _cached!;
  try {
    final tz = await _channel.invokeMethod<String>('timezone');
    if (tz != null && _iana.hasMatch(tz)) return _cached = tz;
  } catch (_) {}
  return 'UTC';
}

@visibleForTesting
void resetDeviceTimezoneForTest() => _cached = null;
