import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dwaneeq/features/stats/breakdown_panel.dart';

void main() {
  test('subcategories are shades of one colour that can be told apart', () {
    const red = Color(0xFFEC4647);
    final shades = BreakdownPanel.shades(red, 5);
    expect(shades, hasLength(5));
    expect(shades.toSet(), hasLength(5));
    final hue = HSLColor.fromColor(red).hue;
    for (final shade in shades) {
      // Hues wrap around, and red is at both ends.
      final apart = (HSLColor.fromColor(shade).hue - hue).abs();
      expect(apart < 3 || 360 - apart < 3, isTrue);
    }
    final lightness = [for (final s in shades) HSLColor.fromColor(s).lightness];
    expect(lightness, [...lightness]..sort());
    expect(BreakdownPanel.shades(red, 1), [red]);
  });
}
