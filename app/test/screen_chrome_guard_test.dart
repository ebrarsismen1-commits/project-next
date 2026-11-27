// D-074 prep guard: screens (lib/features, lib/app.dart) take icons, type sizes, colours and chrome only from
// design_system/, so the visual direction the Founder picks is applied in one place.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _rules = <String, RegExp>{
  'Material icon (use LvIcons)': RegExp(r'(?<![A-Za-z_])Icons\.'),
  'inline font size (use a named text role)': RegExp(r'fontSize\s*:'),
  'inline TextStyle (use textTheme / LevelNumerics)': RegExp(
    r'(?<![A-Za-z_])TextStyle\(',
  ),
  'colour literal (use LevelColors)': RegExp(r'Color\(0x'),
  'Material Colors (use LevelColors)': RegExp(r'(?<![A-Za-z_])Colors\.'),
  'stock Material widget (use its Lv* wrapper)': RegExp(
    r'(?<![A-Za-z_.])(AppBar|TextField|ChoiceChip|FilterChip|InkWell|AlertDialog|SnackBar|CheckboxListTile|'
    r'IconButton|TextButton|ElevatedButton|FilledButton|OutlinedButton|NavigationBar|NavigationDestination|'
    r'BottomNavigationBar|ListTile|SwitchListTile|Switch|Divider|Card|LinearProgressIndicator|'
    r'CircularProgressIndicator|FloatingActionButton)\(',
  ),
  'stock sheet / dialog (use showLvSheet / showLvDialog)': RegExp(
    r'(?<![A-Za-z_])(showModalBottomSheet|showDialog)(<[^>(]*>)?\(',
  ),
};

List<File> _screens() => [
  ...Directory('lib/features')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart')),
  File('lib/app.dart'),
];

void main() {
  test('screens use design_system for icons, type, colour and chrome', () {
    final hits = <String>[];
    for (final f in _screens()) {
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final code = lines[i].split('//').first;
        _rules.forEach((why, re) {
          if (re.hasMatch(code)) hits.add('${f.path}:${i + 1}  $why');
        });
      }
    }
    expect(hits, isEmpty, reason: hits.join('\n'));
  });

  test('the guard really catches each rule', () {
    for (final sample in [
      'Icon(Icons.add)',
      'x.copyWith(fontSize: 12)',
      'TextStyle(height: 1)',
      'Color(0xFF000000)',
      'Colors.red',
      'AppBar(title: t)',
      'const CircularProgressIndicator()',
      'showModalBottomSheet<bool>(context: c)',
    ]) {
      expect(
        _rules.values.any((re) => re.hasMatch(sample)),
        isTrue,
        reason: sample,
      );
    }
    for (final ok in [
      'LvIcons.add',
      'LvAppBar(title: t)',
      'LevelColors.of(c)',
      'showLvSheet<bool>(context: c)',
      'TextButton.styleFrom(',
    ]) {
      expect(_rules.values.any((re) => re.hasMatch(ok)), isFalse, reason: ok);
    }
  });
}
