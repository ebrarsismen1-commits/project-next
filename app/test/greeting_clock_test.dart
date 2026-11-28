// Store captures (Brand): the Home kicker must match the 09:41 status bar, so a debug build can fix the greeting's
// hour with --dart-define=CAPTURE_HOUR=9. It changes only the greeting's clock, never in a release build.
import 'package:flutter_test/flutter_test.dart';
import 'package:project_next/features/home.dart' show greetingClock;

void main() {
  final night = DateTime(2026, 11, 29, 2, 40);

  test('no override: the real clock', () {
    expect(greetingClock(night, captureHour: -1, release: false), night);
  });

  test('debug override: same day at the capture hour', () {
    expect(greetingClock(night, captureHour: 9, release: false), DateTime(2026, 11, 29, 9));
  });

  test('a release build ignores the override', () {
    expect(greetingClock(night, captureHour: 9, release: true), night);
  });

  test('an out-of-range hour is ignored', () {
    expect(greetingClock(night, captureHour: 24, release: false), night);
  });
}
