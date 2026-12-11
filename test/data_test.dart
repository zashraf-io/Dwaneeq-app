import 'dart:io';

import 'package:dwaneeq/data/appearance.dart';
import 'package:dwaneeq/data/rates.dart';
import 'package:dwaneeq/data/update.dart';
import 'package:dwaneeq/ui/look.dart';
import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('downloaded rates', () {
    final day = CalendarDate.parse('2026-03-10');
    const good =
        '{"date":"2026-03-10","usd":{"usd":1,"egp":50.12345678,"sar":3.75,'
        '"aed":3.6725,"eur":0.86,"gbp":0.75,"kwd":0.307,"btc":0.00001}}';

    test('are read exactly, without currencies the app does not have', () {
      final rates = readRates(good, day)!;
      expect(rates, hasLength(Currency.all.length - 1));
      expect(rates.first.currency, Currency.egp);
      expect(rates.first.perUsd, Rate.parse('50.12345678'));
      expect(rates.first.date, day);
    });

    test('are refused if they are wrong', () {
      for (final bad in [
        '<html></html>',
        '[]',
        '{"date":"2026-03-10"}',
        good.replaceFirst('2026-03-10', '2026-03-09'),
        good.replaceFirst('50.12345678', '0'),
        good.replaceFirst('50.12345678', '"50"'),
        good.replaceFirst('"egp"', '"xxx"'),
      ]) {
        expect(readRates(bad, day), isNull, reason: bad);
      }
    });
  });

  test('a newer version is recognised', () {
    String? found(String tag) =>
        newerVersion('{"tag_name":"$tag"}', current: '1.9.2');
    expect(found('v1.10.0'), '1.10.0');
    expect(found('2.0.0'), '2.0.0');
    for (final old in ['v1.9.2', 'v1.9.1', 'v0.99.99', 'nightly']) {
      expect(found(old), isNull);
    }
    expect(newerVersion('<html>'), isNull);
    expect(newerVersion('[]'), isNull);
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('\nversion: $appVersion+'),
    );
  });

  test('the look is remembered, and a damaged file does no harm', () {
    final folder = Directory.systemTemp.createTempSync();
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/appearance.json');
    ProviderContainer start() {
      final container = ProviderContainer(
        overrides: [appearanceFileProvider.overrideWithValue(file)],
      );
      addTearDown(container.dispose);
      return container;
    }

    expect(start().read(appearanceProvider).colours, ColourTheme.black);
    start()
        .read(appearanceProvider.notifier)
        .choose(
          mode: ThemeMode.light,
          colours: ColourTheme.red,
          writesNotes: true,
        );
    expect(start().read(appearanceProvider), (
      mode: ThemeMode.light,
      colours: ColourTheme.red,
      writesNotes: true,
    ));
    file.writeAsStringSync('{"mode":');
    expect(start().read(appearanceProvider).mode, ThemeMode.dark);
  });

  for (final brightness in Brightness.values) {
    for (final colours in ColourTheme.values) {
      test('text is readable in ${brightness.name} ${colours.name}', () {
        final look = Look.of(colours, brightness);
        double contrast(Color a, Color b) {
          final [low, high] = [a.computeLuminance(), b.computeLuminance()]
            ..sort();
          return (high + 0.05) / (low + 0.05);
        }

        for (final (name, text, fill) in [
          for (final fill in [look.page, look.panel, look.tile, look.button])
            ('text', look.text, fill),
          for (final fill in [look.page, look.panel, look.tile]) ...[
            ('muted', look.muted, fill),
            ('good', look.good, fill),
            ('bad', look.bad, fill),
          ],
          ('chosen', look.onChosen, look.chosen),
          ('gold', Look.onColour(Look.gold), Look.gold),
          ('income', Colors.white, Look.incomeFill),
          ('expense', Colors.white, Look.expenseFill),
        ]) {
          expect(
            contrast(text, fill),
            greaterThanOrEqualTo(4.5),
            reason: '$name on $fill',
          );
        }
      });
    }
  }
}
