import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:dwaneeq/data/appearance.dart';
import 'package:dwaneeq/data/rates.dart';
import 'package:dwaneeq/data/update.dart';
import 'package:dwaneeq/ui/look.dart';
import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart' hide Actions;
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

  group('the rate keeper', () {
    final today = CalendarDate.parse('2026-03-10');
    List<MarketRate> ratesOf(CalendarDate day, String egp) => [
      for (final currency in Currency.all)
        if (currency != Currency.usd)
          MarketRate(
            day,
            currency,
            Rate.parse(currency == Currency.egp ? egp : '1'),
          ),
    ];
    late Actions actions;
    late List<CalendarDate> fromPublic;
    late List<List<CalendarDate>> fromServer;
    setUp(() {
      final db = LocalDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      actions = Actions(db);
      fromPublic = [];
      fromServer = [];
    });
    RateKeeper keeper({
      Map<CalendarDate, List<MarketRate>>? onServer,
      bool signedIn = true,
    }) => RateKeeper(
      actions.rates,
      (day) async {
        fromPublic.add(day);
        return ratesOf(day, '49');
      },
      () => DateTime(2026, 3, 10, 12),
      fromServer: (days) async {
        if (!signedIn) return null;
        fromServer.add(days);
        return {
          for (final day in days)
            if (onServer != null) day: ?onServer[day],
        };
      },
    );
    Future<Rate?> egpOn(CalendarDate day) async => (await actions.rates.suggest(
      Currency.usd,
      day,
      base: Currency.egp,
    ))?.rate;

    test('come from the server, all in one question', () async {
      final yesterday = today.addDays(-1);
      final rates = keeper(
        onServer: {
          today: ratesOf(today, '50.5'),
          yesterday: ratesOf(yesterday, '50.4'),
        },
      );
      expect(await rates.refresh(), isTrue);
      expect(fromServer, [
        [today, yesterday],
      ]);
      expect(fromPublic, isEmpty);
      expect(await egpOn(today), Rate.parse('50.5'));
    });

    test('come from the public source when the server misses a day', () async {
      final rates = keeper(onServer: {});
      expect(await rates.refresh(), isTrue);
      expect(fromServer, hasLength(1));
      expect(fromPublic, [today]);
      expect(await egpOn(today), Rate.parse('49'));
    });

    test('come from the public source when signed out', () async {
      final rates = keeper(signedIn: false);
      expect(await rates.refresh(), isTrue);
      expect(fromPublic, [today]);
    });

    test('of one day are asked from the server first', () async {
      final day = CalendarDate.parse('2026-02-01');
      final rates = keeper(onServer: {day: ratesOf(day, '48')});
      expect(await rates.ensure(day), isTrue);
      expect(fromPublic, isEmpty);
      expect(await egpOn(day), Rate.parse('48'));
    });
  });

  test('a newer version is recognised', () {
    String? found(String tag) =>
        newerRelease('{"tag_name":"$tag"}', current: '1.9.2')?.version;
    expect(found('v1.10.0'), '1.10.0');
    expect(found('2.0.0'), '2.0.0');
    for (final old in ['v1.9.2', 'v1.9.1', 'v0.99.99', 'nightly']) {
      expect(found(old), isNull);
    }
    expect(newerRelease('<html>'), isNull);
    expect(newerRelease('[]'), isNull);
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('\nversion: $appVersion+'),
    );
  });

  group('an update', () {
    const site =
        'https://github.com/zashraf-io/Dwaneeq-app/releases/download/v9.0.0';
    final apk = utf8.encode('the new app');
    final sum = sha256.convert(apk).toString();
    String answer({String apkUrl = '$site/Dwaneeq-9.0.0.apk', int? size}) =>
        jsonEncode({
          'tag_name': 'v9.0.0',
          'assets': [
            {
              'name': 'Dwaneeq-9.0.0.apk',
              'browser_download_url': apkUrl,
              'size': size ?? apk.length,
            },
            {
              'name': 'Dwaneeq-9.0.0-setup.exe',
              'browser_download_url': '$site/Dwaneeq-9.0.0-setup.exe',
              'size': 5,
            },
            {
              'name': 'SHA256SUMS',
              'browser_download_url': '$site/SHA256SUMS',
              'size': 200,
            },
          ],
        });
    late Directory folder;
    late Map<String, List<int>> online;
    Future<Stream<List<int>>> fetch(Uri url) async =>
        Stream.value(online['$url']!);
    setUp(() {
      folder = Directory.systemTemp.createTempSync();
      online = {
        '$site/Dwaneeq-9.0.0.apk': apk,
        '$site/SHA256SUMS': utf8.encode(
          '$sum  Dwaneeq-9.0.0.apk\n${'0' * 64}  Dwaneeq-9.0.0-setup.exe\n',
        ),
      };
    });
    tearDown(() => folder.deleteSync(recursive: true));

    test('takes the file for this device', () {
      final lowerCase = answer(apkUrl: '$site/Dwaneeq-9.0.0.apk'.toLowerCase());
      expect(newerRelease(lowerCase, fileEnding: '.apk')!.canInstall, isTrue);
      expect(newerRelease(answer(), fileEnding: '.apk')!.file!.size, 11);
      expect(
        newerRelease(answer(), fileEnding: '-setup.exe')!.file!.name,
        'Dwaneeq-9.0.0-setup.exe',
      );
      final pageOnly = newerRelease(answer())!;
      expect(pageOnly.version, '9.0.0');
      expect(pageOnly.canInstall, isFalse);
    });

    test('comes only from this app\'s releases on GitHub', () {
      for (final url in [
        'http://github.com/zashraf-io/Dwaneeq-app/releases/download/v9.0.0/a',
        'https://github.com:8443/zashraf-io/Dwaneeq-app/releases/download/v9.0.0/a',
        'https://github.com/someone/dwaneeq-app/releases/download/v9.0.0/a',
        'https://example.com/zashraf-io/Dwaneeq-app/releases/download/v9.0.0/a',
      ]) {
        final release = newerRelease(answer(apkUrl: url), fileEnding: '.apk')!;
        expect(release.canInstall, isFalse, reason: url);
      }
    });

    test('is downloaded and checked', () async {
      final release = newerRelease(answer(), fileEnding: '.apk')!;
      final progress = <double>[];
      final file = await downloadUpdate(
        release,
        folder,
        fetch: fetch,
        onProgress: progress.add,
      );
      expect(file.readAsBytesSync(), apk);
      expect(progress.last, 1);
    });

    test('is refused if it was changed', () async {
      online['$site/Dwaneeq-9.0.0.apk'] = utf8.encode('the bad app');
      final release = newerRelease(answer(), fileEnding: '.apk')!;
      await expectLater(
        downloadUpdate(release, folder, fetch: fetch),
        throwsA(isA<UpdateFailed>()),
      );
      expect(folder.listSync(), isEmpty);
    });

    test('is refused if its size is wrong or it has no sum', () async {
      final longer = newerRelease(answer(size: 5), fileEnding: '.apk')!;
      await expectLater(
        downloadUpdate(longer, folder, fetch: fetch),
        throwsA(isA<UpdateFailed>()),
      );
      final shorter = newerRelease(answer(size: 50), fileEnding: '.apk')!;
      await expectLater(
        downloadUpdate(shorter, folder, fetch: fetch),
        throwsA(isA<UpdateFailed>()),
      );
      online['$site/SHA256SUMS'] = utf8.encode('');
      final release = newerRelease(answer(), fileEnding: '.apk')!;
      await expectLater(
        downloadUpdate(release, folder, fetch: fetch),
        throwsA(isA<UpdateFailed>()),
      );
    });

    test('sums are read in the usual formats', () {
      final sums = '${'A' * 64} *one.exe\n${'b' * 64}  two.apk\n';
      expect(sumOf(sums, 'one.exe'), 'a' * 64);
      expect(sumOf(sums, 'two.apk'), 'b' * 64);
      expect(sumOf(sums, 'three'), isNull);
    });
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
