import 'package:flutter/widgets.dart';

/// How large the phone writes. The app follows it up to one and three tenths.
abstract final class LavkooLetters {
  /// Whether words need more room than what stands side by side was drawn for.
  static bool areLarge(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(10) > 11.5;

  /// The width of the longest word of [names]: what a place needs so that none of them breaks.
  static double widestWord(
          BuildContext context, Iterable<String> names, TextStyle style) =>
      _widest(context, names, style,
          (TextPainter written) => written.minIntrinsicWidth);

  /// The width of the longest of [names] on one line.
  static double widestLine(
          BuildContext context, Iterable<String> names, TextStyle style) =>
      _widest(context, names, style, (TextPainter written) => written.width);

  static double _widest(BuildContext context, Iterable<String> names,
      TextStyle style, double Function(TextPainter written) of) {
    double widest = 0;
    for (final String name in names) {
      final TextPainter written = TextPainter(
        text: TextSpan(text: name, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      if (of(written) > widest) widest = of(written);
      written.dispose();
    }

    return widest;
  }
}
