import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What something costs, and where it was reduced also what it cost before and by how much it fell.
class LavkooPriceWidget extends StatelessWidget {
  const LavkooPriceWidget({
    super.key,
    required this.now,
    this.before,
    this.off,
    this.size = 17,
    this.isInLine = false,
    this.align = CrossAxisAlignment.start,
  });

  /// Finished amounts with their currency.
  final String now;
  final String? before;

  /// "-5 %", or the amount that was taken off.
  final String? off;
  final double size;

  /// Beside each other as far as there is room; under each other otherwise.
  final bool isInLine;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final List<Widget> parts = <Widget>[
      FittedBox(
        fit: BoxFit.scaleDown,
        child: LavkooFigureText(now,
            size: size, weight: size < 24 ? 450 : null, color: palette.text),
      ),
      if (before != null) LavkooPriceBeforeText(before!, size: _sizeBeside),
      if (off != null)
        LavkooFigureText(off!,
            size: _smallestFigure, weight: 650, color: palette.warning),
    ];

    return isInLine
        ? Wrap(
            spacing: 8,
            runSpacing: 3,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: parts)
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: align,
            spacing: 3,
            children: parts);
  }

  double get _sizeBeside => math.max(size * .62, 13.5);

  /// The currency and the decimals of a figure are drawn smaller than it: they are still to be read.
  static const double _smallestFigure = 15;
}

/// An amount that is not asked for: a line goes through it, and it is said to be the one from before.
class LavkooPriceBeforeText extends StatelessWidget {
  const LavkooPriceBeforeText(this.text, {super.key, this.size = 14});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Color ink = LavkooPalette.of(context).mutedText;

    return Text(
      text,
      maxLines: 1,
      textDirection: TextDirection.ltr,
      semanticsLabel: '${getTranslated('price_before', context)} $text',
      style: LavkooType.figure(size, weight: 450, color: ink).copyWith(
        decoration: TextDecoration.lineThrough,
        decorationColor: ink,
        decorationThickness: 1.8,
      ),
    );
  }
}
