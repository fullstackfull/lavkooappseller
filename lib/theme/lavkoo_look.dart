import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';

/// The colours of the garden at night, and of the same garden by day.
///
/// The five colours of the house never change ([forest], [ivory], [sand], [sage], [rose]); each light
/// says which of its tones stands where. What is written in [text], [secondText], [mutedText],
/// [primary], [success], [warning] or [error] is readable on [background], [surface] and [surfaceAlt]
/// of the same light; `test/signature_glass_look_test.dart` measures it.
@immutable
class LavkooPalette {
  const LavkooPalette._({
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceOver,
    required this.text,
    required this.secondText,
    required this.mutedText,
    required this.border,
    required this.strongBorder,
    required this.fill,
    required this.strongFill,
    required this.success,
    required this.successMark,
    required this.successLow,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.error,
    required this.errorMark,
    required this.errorSoft,
    required this.accentBright,
    required this.before,
    required this.rest,
    required this.badge,
    required this.onBadge,
    required this.heat,
    required this.series,
  });

  static const Color forest = Color(0xFF053522);
  static const Color ivory = Color(0xFFF7F4EA);
  static const Color sand = Color(0xFFC9A77E);
  static const Color sage = Color(0xFFC7D3C2);
  static const Color rose = Color(0xFFD9A3AD);

  static const LavkooPalette light = LavkooPalette._(
    primary: forest,
    onPrimary: ivory,
    accent: Color(0xFFA8702F),
    background: Color(0xFFE6EEE4),
    surface: Color(0xFFFBFDF9),
    surfaceAlt: Color(0xFFE2EBDF),
    surfaceOver: Color(0xFFFDFEFC),
    text: Color(0xFF06291B),
    secondText: Color(0xFF2C4A3E),
    mutedText: Color(0xFF415C50),
    border: Color(0x1C063522),
    strongBorder: Color(0x38063522),
    fill: Color(0x0E063522),
    strongFill: Color(0x1A063522),
    success: Color(0xFF0B6348),
    successMark: Color(0xFF0F7A5A),
    successLow: Color(0xFF9ED0BB),
    successSoft: Color(0xFFD9ECDF),
    warning: Color(0xFF764506),
    warningSoft: Color(0xFFF7E6CB),
    error: Color(0xFF8B2844),
    errorMark: Color(0xFFB03F5C),
    errorSoft: Color(0xFFF5E0E4),
    accentBright: Color(0xFF8F5D20),
    before: Color(0xFFA28453),
    rest: Color(0xFF6F8B7A),
    badge: Color(0xFF87520F),
    onBadge: Color(0xFFFFFFFF),
    heat: <Color>[
      Color(0x0D063522),
      Color(0xFFD3E6DA),
      Color(0xFFA5CDB8),
      Color(0xFF5FA98A),
      Color(0xFF1F7D5C),
      Color(0xFF074A32),
    ],
    series: <Color>[
      Color(0xFF0F7A5A),
      Color(0xFFBD8436),
      Color(0xFFB8506A),
      Color(0xFF2F7DB0),
      Color(0xFF6E7F1F),
      Color(0xFF7F5FB0),
    ],
  );

  static const LavkooPalette dark = LavkooPalette._(
    primary: ivory,
    onPrimary: Color(0xFF0A2A1E),
    accent: Color(0xFFDFBD8D),
    background: Color(0xFF04140D),
    surface: Color(0xFF0B271C),
    surfaceAlt: Color(0xFF183F2F),
    surfaceOver: Color(0xFF0C2B1F),
    text: ivory,
    secondText: Color(0xFFCBD8CD),
    mutedText: Color(0xFF9DB4A5),
    border: Color(0x1FC7DDCF),
    strongBorder: Color(0x3DC7DDCF),
    fill: Color(0x12C7E2D2),
    strongFill: Color(0x24C7E2D2),
    success: Color(0xFF63DCAF),
    successMark: Color(0xFF3CC796),
    successLow: Color(0xFF17684C),
    successSoft: Color(0xFF11422F),
    warning: Color(0xFFECD0A6),
    warningSoft: Color(0xFF3B3A21),
    error: Color(0xFFF4AEBB),
    errorMark: Color(0xFFEE9AAB),
    errorSoft: Color(0xFF43262D),
    accentBright: Color(0xFFF7E6C9),
    before: Color(0xFF9A8058),
    rest: Color(0xFF5F8572),
    badge: Color(0xFFDFBD8D),
    onBadge: Color(0xFF0A2A1E),
    heat: <Color>[
      Color(0x0EC7E2D2),
      Color(0xFF14432F),
      Color(0xFF1A6146),
      Color(0xFF249270),
      Color(0xFF4FD0A0),
      Color(0xFFB5F7DC),
    ],
    series: <Color>[
      Color(0xFF2AA981),
      Color(0xFFC98A35),
      Color(0xFFB94F74),
      Color(0xFF4D9BD3),
      Color(0xFF859A2E),
      Color(0xFF9C7FD6),
    ],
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

  /// The sand lamp as a mark: a line, a dot, an icon. For words in sand there is [warning].
  final Color accent;

  /// [accent] where it shines most: the first stop of a road, the edge of what is chosen.
  final Color accentBright;

  final Color background;
  final Color surface;

  /// A part inside a [surface]: a picture that is still loading, a track, a chip.
  final Color surfaceAlt;

  /// What floats over the page: a sheet, a menu, a question.
  final Color surfaceOver;

  final Color text;

  /// Words that belong to a figure and stand beside it.
  final Color secondText;

  /// Words nobody has to read first.
  final Color mutedText;

  final Color border;
  final Color strongBorder;

  /// A breath of colour on whatever lies behind: the ground of a segment, of a round button.
  final Color fill;
  final Color strongFill;

  final Color success;
  final Color successMark;

  /// Where a green bar runs out to.
  final Color successLow;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color error;
  final Color errorMark;
  final Color errorSoft;

  /// The same measure in the period before, and everything that is neither chosen nor before.
  final Color before;
  final Color rest;

  final Color badge;
  final Color onBadge;

  /// Six steps of light, from an hour without an order to the fullest one.
  final List<Color> heat;

  /// The colours of several lines in one chart, always in this order.
  final List<Color> series;
}

/// The corners of the look.
abstract final class LavkooShape {
  /// The pane that leads a page, and a sheet.
  static const double stage = 28;
  static const double card = 24;
  static const double inner = 16;

  /// A photograph.
  static const double photo = 16;
  static const double input = 16;
  static const double glass = 28;
  static const double button = 999;

  /// The least height of anything that is touched.
  static const double touch = 48;

  /// A pane through which nothing shines, for a decoration that cannot be a `LavkooPaneWidget`.
  static BoxDecoration paper(BuildContext context, {double corner = card}) =>
      BoxDecoration(
          gradient: LavkooLight.of(context).paperGradient,
          borderRadius: BorderRadius.circular(corner),
          border: Border.all(color: LavkooPalette.of(context).border));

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

/// The letters of the look: Tajawal for a page in Arabic, Montserrat for one in English, and thin
/// [figures] for a number that stands alone, in both.
///
/// The shared text styles are read without a context, so the language is told here by the app itself
/// before it builds a page.
abstract final class LavkooType {
  static const String arabic = 'Tajawal';
  static const String latin = 'Montserrat';

  /// Montserrat again, as one file that draws every weight between 200 and 700 and gives every digit
  /// the same width. It has digits, signs and Latin letters only.
  static const String figures = 'LavkooFigures';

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

  /// A number that stands alone. The larger it is the thinner and the closer it is set.
  static TextStyle figure(double size, {double? weight, Color? color}) {
    final double drawn =
        weight ?? (size >= 44 ? 250 : (size >= 24 ? 300 : 400));

    return TextStyle(
      fontFamily: figures,
      fontFamilyFallback: const <String>[latin, arabic],
      fontSize: size,
      height: 1.05,
      color: color,
      letterSpacing: size >= 24 ? -size * .035 : 0,
      fontWeight: FontWeight.values[(drawn / 100).round().clamp(1, 9) - 1],
      fontVariations: <FontVariation>[FontVariation.weight(drawn)],
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
  }

  /// A price that no longer counts. In the letters of the figures, since the line through a word is as
  /// thin as a hair in the Arabic ones and nobody sees it.
  static TextStyle struck(double size, Color color) =>
      figure(size, weight: 500, color: color).copyWith(
          height: 1.4,
          decoration: TextDecoration.lineThrough,
          decorationColor: color);

  /// Words in the letters of the language being read, never set apart or drawn together.
  static TextStyle words(double size, FontWeight weight, [Color? color]) =>
      TextStyle(
        fontFamily: family,
        fontFamilyFallback: fallback,
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: 0,
      );

  /// The name of a page.
  static TextStyle get pageTitle => words(27, FontWeight.w800);

  /// The name of a part of a page, and of a sheet.
  static TextStyle get title => words(17, FontWeight.w800);

  /// The name of a figure, a row, a button.
  static TextStyle get label => words(14, FontWeight.w700);

  /// What is said about it. Nothing that is read is written smaller.
  static TextStyle get note => words(14, FontWeight.w500);

  /// The smallest words there are, for a name under a mark.
  static TextStyle get small => words(13, FontWeight.w700);

  /// The name of a field on the edge of it. Flutter draws it at three quarters, so this is [small] once it is there.
  static TextStyle get nameOnTheEdge => words(17.4, FontWeight.w600);

  /// A number on the axis of a chart, the smallest there is.
  static TextStyle get axis => figure(12, weight: 500);
}
