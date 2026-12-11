import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:test/test.dart';

void main() {
  test('Arabic and Persian numbers become Western', () {
    expect(westernDigits('١٢٫٥ ج'), '12.5 ج');
    expect(westernDigits('۱۲۳'), '123');
    expect(westernDigits('76'), '76');
  });

  test('spellings of one word are equal', () {
    expect(comparable('قَهـوة'), comparable('قهوه'));
    expect(comparable('أحمد'), comparable('احمد'));
    expect(comparable(' Food '), comparable('food'));
  });

  test('one wrong letter is found in longer words only', () {
    expect(isProbablySame('مواصلت', 'مواصلات'), isTrue);
    expect(isProbablySame('مواصالت', 'مواصلات'), isTrue);
    expect(isProbablySame('كهرباء', 'كهربا'), isTrue);
    expect(isProbablySame('عيش', 'عيد'), isFalse);
    expect(isProbablySame('قهوة', 'طعام'), isFalse);
  });

  test('similar names come best first', () {
    final names = ['Fast food', 'Foot', 'Food', 'Foods', 'Rent'];
    expect(similar('food', names, (name) => name), [
      'Food',
      'Foods',
      'Fast food',
      'Foot',
    ]);
    expect(similar(' ', names, (name) => name), isEmpty);
  });
}
