import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Words of the look are read by somebody at a counter all day, so each colour that carries them is measured on each ground it stands on
/// (WCAG 2.2 AA: 4.5 for words).
void main() {
  const Map<String, LavkooPalette> looks = <String, LavkooPalette>{
    'light': LavkooPalette.light,
    'dark': LavkooPalette.dark,
  };

  double ratio(Color one, Color other) {
    final double a = one.computeLuminance();
    final double b = other.computeLuminance();

    return (a > b ? a + .05 : b + .05) / (a > b ? b + .05 : a + .05);
  }

  for (final MapEntry<String, LavkooPalette> look in looks.entries) {
    final LavkooPalette palette = look.value;
    final Map<String, Color> grounds = <String, Color>{
      'the page': palette.background,
      'a card': palette.surface,
      'a part of a card': palette.surfaceAlt,
    };
    final Map<String, Color> words = <String, Color>{
      'text': palette.text,
      'muted text': palette.mutedText,
      'primary': palette.primary,
      'success': palette.success,
      'warning': palette.warning,
      'error': palette.error,
    };

    group('in the ${look.key} look', () {
      for (final MapEntry<String, Color> word in words.entries) {
        for (final MapEntry<String, Color> ground in grounds.entries) {
          test('${word.key} is readable on ${ground.key}', () {
            expect(ratio(word.value, ground.value), greaterThanOrEqualTo(4.5));
          });
        }
      }

      test('a button is readable', () {
        expect(ratio(palette.onPrimary, palette.primary),
            greaterThanOrEqualTo(4.5));
      });
    });
  }

  test('the colours are those of the identity', () {
    expect(LavkooPalette.light.primary, const Color(0xFF053522));
    expect(LavkooPalette.light.background, const Color(0xFFF7F4EA));
    expect(LavkooPalette.light.accent, const Color(0xFFC9A77E));
  });
}
