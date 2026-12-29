import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_texture.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A share of a whole as an open ring with its figure in the middle: how many orders went out in time,
/// how much of the shop is set up. A line across it is where the share stood before.
class LavkooRingWidget extends StatelessWidget {
  const LavkooRingWidget({
    super.key,
    required this.part,
    required this.spoken,
    required this.child,
    this.before,
    this.isOfConcern = false,
    this.size = 128,
  });

  /// From 0 to 1.
  final double part;
  final double? before;

  /// What the ring says, in words. The figure in the middle is then not read a second time.
  final String spoken;
  final Widget child;

  /// Sand instead of emerald, for a share that asks for a hand.
  final bool isOfConcern;
  final double size;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: spoken,
      child: SizedBox.square(
        dimension: size,
        child: LavkooGrown(
          data: part,
          painted: (LavkooGrowth growth) => _Ring(
            part: part.clamp(0, 1),
            before: before?.clamp(0, 1),
            palette: palette,
            light: isOfConcern
                ? <Color>[palette.before, palette.accent]
                : LavkooLight.of(context).goal,
            isRtl: Directionality.of(context) == TextDirection.rtl,
            growth: growth,
          ),
          child: Padding(
            padding: EdgeInsets.all(size * .17),
            child: Center(child: FittedBox(child: child)),
          ),
        ),
      ),
    );
  }
}

class _Ring extends CustomPainter {
  _Ring({
    required this.part,
    required this.before,
    required this.palette,
    required this.light,
    required this.isRtl,
    required this.growth,
  }) : super(repaint: growth.way);

  final double part;
  final double? before;
  final LavkooPalette palette;
  final List<Color> light;
  final bool isRtl;
  final LavkooGrowth growth;

  /// Open at its foot: it begins low at the side a line is read from.
  static const double _begins = 135 * math.pi / 180;
  static const double _whole = 270 * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    if (isRtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final double width = size.width * .09;
    final Rect round = (Offset.zero & size).deflate(width / 2 + 1);
    Paint stroke(double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width;

    canvas.drawArc(round, _begins, _whole, false,
        stroke(width)..color = palette.strongFill);
    final double sweep = _whole * part * growth.of(0);
    canvas.drawArc(
        round,
        _begins + sweep,
        _whole - sweep,
        false,
        LavkooTexture.hatch(palette.strongBorder)
          ..style = PaintingStyle.stroke
          ..strokeWidth = width);
    if (part > 0) {
      canvas.drawArc(
          round,
          _begins,
          sweep,
          false,
          stroke(width)
            ..shader = SweepGradient(
              transform: const GradientRotation(_begins - .2),
              endAngle: _whole + .4,
              colors: light,
            ).createShader(round));
    }

    if (before != null) {
      final double angle = _begins + _whole * before!;
      final Offset middle = round.center;
      canvas.drawLine(
          middle + Offset.fromDirection(angle, round.width / 2 - width * .8),
          middle + Offset.fromDirection(angle, round.width / 2 + width * .5),
          stroke(2.5)..color = palette.text);
    }
  }

  @override
  bool shouldRepaint(_Ring old) =>
      old.part != part ||
      old.before != before ||
      old.palette != palette ||
      old.light != light ||
      old.isRtl != isRtl;
}
