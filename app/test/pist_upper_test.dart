// Brand tokens v2 trap 2: UPPER roles need locale-aware uppercasing (tr/az: i→İ, ı→I).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_next/core/format.dart';

void main() {
  test('Turkish uppercase keeps the dot on i', () {
    expect(
      upperFor(const Locale('tr'), 'Sıralama · Takip · Şimdi değil'),
      'SIRALAMA · TAKİP · ŞİMDİ DEĞİL',
    );
    expect(upperFor(const Locale('tr'), 'ilk ısınma'), 'İLK ISINMA');
  });
  test('other locales use the plain uppercase', () {
    expect(upperFor(const Locale('en'), 'this week'), 'THIS WEEK');
    expect(upperFor(const Locale('ar'), 'أسبوع'), 'أسبوع');
  });
}
