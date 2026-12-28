import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_texture.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One hand-over of the money: what it is called, how many lines went through it, what they came to and
/// what was kept on the way.
class MoneyStop {
  const MoneyStop({
    required this.name,
    required this.lines,
    required this.figure,
    this.amount,
    this.kept,
  });

  final String name;
  final int lines;

  /// The amount as it is written, or the words that stand where there is none.
  final String figure;
  final double? amount;

  /// The commission, which stands on top of what was left of it.
  final double? kept;
}

/// What was sold, what was written down for it and what reached the balance, as three glasses beside each
/// other: poured to the same line, nothing was lost on the way; what is missing in the last one is
/// hatched.
class WayOfTheMoneyWidget extends StatelessWidget {
  const WayOfTheMoneyWidget({super.key, required this.stops});

  final List<MoneyStop> stops;

  static const double _height = 118;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isLeftToRight = Directionality.of(context) == TextDirection.ltr;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ExcludeSemantics(
          child: LavkooGrown(
            data: Object.hashAll(stops.map((MoneyStop stop) => stop.amount)),
            painted: (LavkooGrowth growth) => _GlassesPainter(
              growth: growth,
              stops: stops,
              palette: palette,
              isLeftToRight: isLeftToRight,
            ),
            child: const SizedBox(height: _height, width: double.infinity),
          ),
        ),
        const SizedBox(height: 10),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          for (final MoneyStop stop in stops)
            Expanded(child: _stop(context, stop)),
        ]),
      ],
    );
  }

  Widget _stop(BuildContext context, MoneyStop stop) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(children: <Widget>[
        Text(stop.name,
            textAlign: TextAlign.center,
            style: LavkooType.label.copyWith(height: 1.3, color: palette.text)),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: LavkooFigureText(stop.figure,
              size: 18, color: palette.text, markColor: palette.accent),
        ),
        Text('${stop.lines} ${getTranslated('order_lines', context)}',
            textAlign: TextAlign.center,
            style: LavkooType.note
                .copyWith(fontSize: 13, color: palette.mutedText)),
      ]),
    );
  }
}

class _GlassesPainter extends CustomPainter {
  _GlassesPainter({
    required this.growth,
    required this.stops,
    required this.palette,
    required this.isLeftToRight,
  }) : super(repaint: growth.way);

  final LavkooGrowth growth;
  final List<MoneyStop> stops;
  final LavkooPalette palette;
  final bool isLeftToRight;

  static const double _wide = 54;
  static const Radius _round = Radius.circular(14);

  double get _most => stops.fold(
      0,
      (double most, MoneyStop stop) =>
          math.max(most, (stop.amount ?? 0) + (stop.kept ?? 0)));

  double _high(Size size, double? amount) =>
      _most == 0 ? 0 : (size.height - 8) * (amount ?? 0) / _most;

  Rect _glass(Size size, int index) {
    final double room = size.width / stops.length;
    final int place = isLeftToRight ? index : stops.length - 1 - index;

    return Rect.fromLTWH(
        room * place + (room - _wide) / 2, 0, _wide, size.height);
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (final (int index, MoneyStop stop) in stops.indexed) {
      final Rect glass = _glass(size, index);
      final RRect shape = RRect.fromRectAndRadius(glass, _round);
      canvas
        ..drawRRect(shape, Paint()..color = palette.fill)
        ..save()
        ..clipRRect(shape);

      final double grown = growth.of(index * 4);
      final double high = _high(size, stop.amount) * grown;
      final Rect money =
          Rect.fromLTWH(glass.left, size.height - high, glass.width, high);
      canvas.drawRect(
          money,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[palette.successMark, palette.successLow],
            ).createShader(glass));

      final double kept = _high(size, stop.kept) * grown;
      if (kept > 0) {
        canvas.drawRect(
            Rect.fromLTWH(glass.left, money.top - kept, glass.width, kept),
            Paint()..color = palette.accent);
      }
      final double missing = index == 0 || stop.kept != null
          ? 0
          : _high(size, stops[index - 1].amount) - _high(size, stop.amount);
      if (missing > 1) {
        canvas.drawRect(
            Rect.fromLTWH(glass.left, size.height - high - missing * grown,
                glass.width, missing * grown),
            LavkooTexture.hatch(palette.warning));
      }
      canvas
        ..restore()
        ..drawRRect(
            shape.deflate(.5),
            Paint()
              ..style = PaintingStyle.stroke
              ..color = palette.strongBorder);
      if (index < stops.length - 1) _pour(canvas, size, index);
    }
  }

  /// The way from one glass to the next.
  void _pour(Canvas canvas, Size size, int index) {
    final Rect from = _glass(size, index);
    final Rect to = _glass(size, index + 1);
    final double left = math.min(from.right, to.right) + 8;
    final double right = math.max(from.left, to.left) - 8;
    final Paint dot = Paint()..color = palette.mutedText;
    for (double x = left; x <= right; x += 7) {
      canvas.drawCircle(Offset(x, size.height - 16), 1.3, dot);
    }
  }

  @override
  bool shouldRepaint(_GlassesPainter old) =>
      old.stops != stops || old.palette != palette;
}
