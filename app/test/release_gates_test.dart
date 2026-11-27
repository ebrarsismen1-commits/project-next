// Release gates (Brand A-3/A-4, Phase 5). Skipped in normal runs; run before any store submission:
//   flutter test --dart-define=RELEASE_GATES=true test/release_gates_test.dart
// Each gate fails until its blocker is resolved, so a submission build can't slip through.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _gates = bool.fromEnvironment('RELEASE_GATES');

void main() {
  test('A-3: no screen still shows the legal-text placeholder (counsel texts needed, Founder)', () {
    final uses = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where(
          (f) => f.path.endsWith('.dart') && !f.path.contains('design_system'),
        )
        .where((f) => f.readAsStringSync().contains('LvLegalSlot('))
        .map((f) => f.path)
        .toList();
    expect(
      uses,
      isEmpty,
      reason: 'Replace LvLegalSlot with approved legal text',
    );
  }, skip: !_gates);

  test('A-4: Arabic is offered only once its copy exists', () {
    final arb = File('lib/l10n/app_ar.arb').readAsStringSync();
    final enabled = const bool.fromEnvironment('ENABLE_AR');
    final translated = RegExp(
      r'^\s*"[a-z]\w*":',
      multiLine: true,
    ).allMatches(arb).length;
    expect(
      !enabled || translated > 500,
      isTrue,
      reason: 'ENABLE_AR set but app_ar.arb has $translated keys',
    );
  }, skip: !_gates);
}
