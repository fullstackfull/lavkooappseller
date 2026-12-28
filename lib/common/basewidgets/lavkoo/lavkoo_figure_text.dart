import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A finished figure that stands still: its digits thin, its fraction and its currency smaller. What is
/// no figure but words ("three days", a name) stays in the letters of the page.
class LavkooFigureText extends StatelessWidget {
  const LavkooFigureText(
    this.text, {
    super.key,
    this.size = 20,
    this.weight,
    this.color,
    this.markColor,
    this.align,
    this.maxLines = 1,
  });

  final String text;
  final double size;
  final double? weight;
  final Color? color;
  final Color? markColor;
  final TextAlign? align;
  final int? maxLines;

  /// Digits with no more than a sign, a currency or a unit of four letters beside them.
  static final RegExp _figure = RegExp(
      r'^(?:[-+−]\s?)?[\u2066\u2069\u200E]*(?:[A-Za-z$€£₺%]{1,4}\s?)?[-+−]?[\d,]+(?:\.\d+)?(?:\s?[A-Za-z$€£₺%]{1,4})?[\u2066\u2069\u200E]*$');

  static bool isFigure(String text) => _figure.hasMatch(text);

  @override
  Widget build(BuildContext context) {
    final Color ink = color ?? LavkooPalette.of(context).text;
    if (!isFigure(text)) {
      return Text(text,
          maxLines: maxLines,
          overflow: maxLines == null ? null : TextOverflow.ellipsis,
          textAlign: align,
          style: LavkooType.words(size * .78, FontWeight.w700, ink)
              .copyWith(height: 1.35));
    }

    return Text.rich(
        lavkooFigureSpan(text,
            size: size, weight: weight, color: ink, markColor: markColor),
        maxLines: maxLines,
        textAlign: align,
        textDirection: TextDirection.ltr);
  }
}
