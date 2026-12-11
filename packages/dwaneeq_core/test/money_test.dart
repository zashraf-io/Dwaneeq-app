import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  group('Money', () {
    test('reads and writes exact amounts', () {
      expect(e('12').minor, 1200);
      expect(e('12.5').minor, 1250);
      expect(e('0.05').minor, 5);
      expect(e('-3.25').minor, -325);
      expect(Money.parse('1.234', Currency.kwd).minor, 1234);
      expect(e('-0.05').toDecimalString(), '-0.05');
      expect(e('1000').toString(), '1000.00 EGP');
    });

    test('refuses text that is not an exact amount', () {
      for (final text in [
        '',
        '.',
        '1.',
        '1.234',
        '1e5',
        'nan',
        '1,000',
        '+1',
      ]) {
        expect(() => e(text), throwsFormatException, reason: text);
      }
    });

    test('adds without floating point errors', () {
      expect(e('0.1') + e('0.2'), e('0.3'));
    });

    test('never mixes currencies', () {
      expect(() => e('1') + d('1'), throwsArgumentError);
      expect(() => e('1') < d('1'), throwsArgumentError);
    });
  });

  group('Rate', () {
    test('converts exactly and rounds only the result', () {
      expect(Rate.parse('50').convert(d('100'), egp), e('5000'));
      expect(Rate.parse('53.44321').convert(d('1'), egp), e('53.44'));
      expect(Rate.parse('0.125').convert(d('0.04'), egp), e('0.01'));
      expect(
        Rate.parse('176.5').convert(Money.parse('1.234', Currency.kwd), egp),
        e('217.80'),
      );
    });

    test('is stored as exact text', () {
      expect(Rate.parse('53.44321').toString(), '53.44321');
      expect(Rate.parse('0.0500').toString(), '0.05');
      expect(Rate.parse('50.00'), Rate.parse('50'));
    });

    test('is never zero or negative', () {
      for (final text in ['0', '0.00', '-1', '', 'abc']) {
        expect(() => Rate.parse(text), throwsFormatException, reason: text);
      }
    });
  });

  group('CalendarDate', () {
    test('moves by months without skipping short ones', () {
      expect(day('2026-01-31').addMonths(1), day('2026-02-28'));
      expect(day('2028-01-31').addMonths(1), day('2028-02-29'));
      expect(day('2026-01-31').addMonths(-2), day('2025-11-30'));
      expect(day('2026-12-15').lastOfMonth, day('2026-12-31'));
    });

    test('counts days across a clock change', () {
      expect(day('2026-05-01').daysSince(day('2026-04-01')), 30);
      expect(day('2026-04-23').addDays(2), day('2026-04-25'));
    });

    test('refuses dates that do not exist', () {
      for (final text in ['2026-02-30', '2026-13-01', '2026-1-1', '']) {
        expect(() => day(text), throwsFormatException, reason: text);
      }
    });
  });
}
