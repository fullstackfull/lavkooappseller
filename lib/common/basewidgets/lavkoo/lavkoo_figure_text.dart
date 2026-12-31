import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A finished figure that stands still: its digits thin, its fraction and its currency smaller. It is never
/// cut and never broken onto a second line: where it has no room it stands smaller. What is no figure but
/// words ("three days", a name) stays in the letters of the page.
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
      r'^(?:[-+−]\s?)?[\u2066\u2069\u200E]*(?:[-+−]\s?)?(?:[A-Za-z$€£₺%]{1,4}\s?)?[-+−]?(?:[\d,]+(?:\.\d+)?|\d{1,3}(?:[.\u00A0\u202F]\d{3})+(?:,\d+)?)(?:\s?[A-Za-z$€£₺%]{1,4})?[\u2066\u2069\u200E]*$');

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

    return _InOneLine(
      alignment: switch (align) {
        TextAlign.center => AlignmentDirectional.center,
        TextAlign.end => AlignmentDirectional.centerEnd,
        _ => AlignmentDirectional.centerStart,
      },
      child: Text.rich(
          lavkooFigureSpan(text,
              size: size, weight: weight, color: ink, markColor: markColor),
          maxLines: 1,
          textDirection: TextDirection.ltr),
    );
  }
}

/// Makes its child smaller where it is wider than the place it has, and keeps it standing on the line of
/// the words beside it.
class _InOneLine extends SingleChildRenderObjectWidget {
  const _InOneLine({required this.alignment, required super.child});

  final AlignmentDirectional alignment;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderInOneLine(
      alignment: alignment, textDirection: Directionality.of(context));

  @override
  void updateRenderObject(
          BuildContext context, _RenderInOneLine renderObject) =>
      renderObject
        ..alignment = alignment
        ..textDirection = Directionality.of(context);
}

class _RenderInOneLine extends RenderFittedBox {
  _RenderInOneLine({super.alignment, super.textDirection})
      : super(fit: BoxFit.scaleDown);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) => _lineIn(
      size, child?.size, super.computeDistanceToActualBaseline(baseline));

  @override
  double? computeDryBaseline(
      BoxConstraints constraints, TextBaseline baseline) {
    const BoxConstraints free = BoxConstraints();

    return _lineIn(getDryLayout(constraints), child?.getDryLayout(free),
        child?.getDryBaseline(free, baseline));
  }

  static double? _lineIn(Size own, Size? natural, double? line) {
    if (natural == null || line == null || natural.isEmpty) return line;
    final double scale = math.min(
        1, math.min(own.width / natural.width, own.height / natural.height));

    return (own.height - natural.height * scale) / 2 + line * scale;
  }
}
