import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// The colours of LAVKOO Signature Glass, in the light or in the dark.
///
/// They are the ones the shop's website and the customer app hold (`ExperienceContract` there), built
/// in: this app asks the server for no theme. Every text colour here is readable on [background],
/// [surface] and [surfaceAlt] of its own brightness; `test/signature_glass_look_test.dart` measures it.
@immutable
class LavkooPalette {
  const LavkooPalette._({
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.text,
    required this.mutedText,
    required this.border,
    required this.success,
    required this.warning,
    required this.error,
    required this.glassTint,
  });

  static const LavkooPalette light = LavkooPalette._(
    primary: Color(0xFF053522),
    onPrimary: Color(0xFFF7F4EA),
    accent: Color(0xFFC9A77E),
    background: Color(0xFFF7F4EA),
    surface: Color(0xFFFFFDF7),
    surfaceAlt: Color(0xFFECE8DA),
    text: Color(0xFF0B2E22),
    mutedText: Color(0xFF4D6358),
    border: Color(0xFFDDD7C5),
    success: Color(0xFF1E5B4C),
    warning: Color(0xFF8A5200),
    error: Color(0xFFA8283A),
    glassTint: Color(0xFFFFFDF7),
  );

  static const LavkooPalette dark = LavkooPalette._(
    primary: Color(0xFFF7F4EA),
    onPrimary: Color(0xFF053522),
    accent: Color(0xFFC9A77E),
    background: Color(0xFF04231A),
    surface: Color(0xFF0A3325),
    surfaceAlt: Color(0xFF114032),
    text: Color(0xFFF7F4EA),
    mutedText: Color(0xFFB9C7BC),
    border: Color(0xFF235141),
    success: Color(0xFF8FD0B4),
    warning: Color(0xFFF0C070),
    error: Color(0xFFFFB3BC),
    glassTint: Color(0xFF0B2E22),
  );

  static LavkooPalette of(BuildContext context) =>
      inBrightness(Theme.of(context).brightness);

  static LavkooPalette inBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  /// The words that are read best on [fill], itself laid over [surface]: [text] or [onPrimary].
  Color wordsOn(Color fill) {
    final double behind =
        Color.alphaBlend(fill, surface).computeLuminance() + .05;
    double contrast(Color words) {
      final double light = words.computeLuminance() + .05;
      return light > behind ? light / behind : behind / light;
    }

    return contrast(text) >= contrast(onPrimary) ? text : onPrimary;
  }

  /// What is filled or written in the brand's strongest colour: green by day, ivory by night.
  final Color primary;

  /// Words and icons on [primary], [success], [warning] and [error].
  final Color onPrimary;

  /// Champagne. A line or a dot, never words: it is too pale to be read on ivory.
  final Color accent;
  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color text;
  final Color mutedText;
  final Color border;
  final Color success;
  final Color warning;
  final Color error;
  final Color glassTint;
}

/// The corners of the look.
abstract final class LavkooShape {
  static const double card = 24;
  static const double inner = 16;
  static const double input = 16;
  static const double glass = 28;
  static const double button = 999;

  /// The least height of anything that is touched.
  static const double touch = 48;

  /// A slab of paper: what every group of facts or fields of a page lies on. Solid, with a hairline for
  /// its edge and no shadow, so a page full of them stays quiet and quick to draw.
  static BoxDecoration paper(BuildContext context, {double corner = card}) {
    final LavkooPalette palette = LavkooPalette.of(context);
    return BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(corner),
        border: Border.all(color: palette.border));
  }

  /// A bar at the foot or the head of a page: paper from edge to edge, with one hairline to the page.
  static BoxDecoration bar(BuildContext context, {bool isAtFoot = true}) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final BorderSide line = BorderSide(color: palette.border);
    return BoxDecoration(
        color: palette.surface,
        border: isAtFoot ? Border(top: line) : Border(bottom: line));
  }

  /// The line around a field.
  static OutlineInputBorder field(Color color, [double width = 1]) =>
      OutlineInputBorder(
          borderRadius: BorderRadius.circular(input),
          borderSide: BorderSide(color: color, width: width));
}

/// The letters of the look: Tajawal for a page in Arabic, Montserrat for one in English.
///
/// The shared text styles are read without a context, so the language is told here by the app itself
/// before it builds a page.
abstract final class LavkooType {
  static const String arabic = 'Tajawal';
  static const String latin = 'Montserrat';

  /// Montserrat has no Arabic letters; a name written in Arabic inside an English page takes them from
  /// Tajawal.
  static const List<String> fallback = <String>[arabic];

  static String _languageCode = 'ar';

  static String get languageCode => _languageCode;

  static String get family => _languageCode == 'ar' ? arabic : latin;

  /// Dates are written in the same digits as prices and counts, in every language.
  static void readIn(String languageCode) {
    _languageCode = languageCode;
    DateFormat.useNativeDigitsByDefaultFor('ar', false);
  }
}
