import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_texture.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The way to an opening as a staircase: as many steps as it needs, the ones that are [climbed] lit, and at the top the door, which
/// opens when none is left.
class PlatformStaircase extends StatelessWidget {
  const PlatformStaircase(
      {super.key,
      required this.climbed,
      required this.steps,
      required this.door});

  final int climbed;
  final int steps;

  /// What stands on the last step.
  final Widget door;

  static const double _height = 172;
  static const double _doorWidth = 58;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return ExcludeSemantics(
      child: SizedBox(
        height: _height,
        child: Stack(children: <Widget>[
          Positioned.fill(
            child: LavkooGrown(
              data: (climbed, steps),
              painted: (LavkooGrowth growth) => _Stairs(
                climbed: climbed,
                steps: steps,
                landing: _doorWidth + 6,
                isRtl: Directionality.of(context) == TextDirection.rtl,
                lit: LavkooLight.sandLamp,
                line: palette.accent,
                rest: palette.mutedText,
                growth: growth,
              ),
              child: const SizedBox.expand(),
            ),
          ),
          PositionedDirectional(end: 3, top: 0, child: door),
        ]),
      ),
    );
  }
}

class _Stairs extends CustomPainter {
  _Stairs({
    required this.climbed,
    required this.steps,
    required this.landing,
    required this.isRtl,
    required this.lit,
    required this.line,
    required this.rest,
    required this.growth,
  }) : super(repaint: growth.way);

  final int climbed;
  final int steps;
  final double landing;
  final bool isRtl;
  final List<Color> lit;
  final Color line;
  final Color rest;
  final LavkooGrowth growth;

  static const double _doorHeight = 66;

  @override
  void paint(Canvas canvas, Size size) {
    if (steps == 0) return;
    if (isRtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }

    final double wide = (size.width - landing) / steps;
    final double rise = (size.height - _doorHeight) / (steps + 1);
    for (int at = 0; at < steps; at++) {
      final double top = size.height - rise * (at + 1);
      _step(
          canvas,
          Rect.fromLTRB(wide * at, top, wide * (at + 1) - 3, size.height),
          at < climbed ? growth.of(at) : null);
    }
    _step(
        canvas,
        Rect.fromLTRB(
            size.width - landing, _doorHeight, size.width, size.height),
        climbed == steps ? growth.of(steps) : null);
  }

  /// A step that is [lightOf] so far lit, or one that is still only marked out.
  void _step(Canvas canvas, Rect step, double? lightOf) {
    final RRect shape = RRect.fromRectAndCorners(step,
        topLeft: const Radius.circular(4), topRight: const Radius.circular(4));
    if (lightOf == null) {
      LavkooTexture.broken(canvas, Path()..addRRect(shape), rest, stroke: 1.2);
      return;
    }

    final double alpha = math.min(1, lightOf);
    canvas.drawRRect(
        shape,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              lit[1].withValues(alpha: alpha),
              lit[2].withValues(alpha: alpha * .35),
            ],
          ).createShader(step));
    canvas.drawLine(
        step.topLeft + const Offset(3, 0),
        step.topRight - const Offset(3, 0),
        Paint()
          ..strokeWidth = 2
          ..color = line.withValues(alpha: alpha));
  }

  @override
  bool shouldRepaint(_Stairs old) =>
      old.climbed != climbed || old.steps != steps || old.isRtl != isRtl;
}
