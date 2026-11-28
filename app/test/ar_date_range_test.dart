// Brand P2 (AR_COPYWRITER_LIST): an ar date range reads right to left as a whole, each end isolated.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:project_next/core/format.dart';
import 'package:project_next/features/arena.dart' show dateRange;
import 'package:project_next/l10n/gen/app_localizations.dart';

Future<String> _range(WidgetTester t, Locale locale) async {
  late String out;
  await t.pumpWidget(
    MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Builder(
        builder: (context) {
          out = dateRange(context, '2026-11-22', '2026-12-05');
          return const SizedBox();
        },
      ),
    ),
  );
  return out;
}

void main() {
  testWidgets('ar: RLI around the range, FSI around each end', (t) async {
    final ar = await _range(t, const Locale('ar'));
    final a = appDigits(DateFormat.MMMd('ar')).format(DateTime(2026, 11, 22));
    final b = appDigits(DateFormat.MMMd('ar')).format(DateTime(2026, 12, 5));
    expect(ar, '\u2067\u2068$a\u2069 – \u2068$b\u2069\u2069');
  });

  testWidgets('tr: plain, no direction marks', (t) async {
    expect(await _range(t, const Locale('tr')), '22 Kas – 5 Ara');
  });
}
