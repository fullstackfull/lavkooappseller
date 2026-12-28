import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The van on its road at a striped bar, which is up where it may go.
class PlatformBarrier extends StatelessWidget {
  const PlatformBarrier({super.key, required this.isUp});

  final bool isUp;

  static const double _height = 104;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SizedBox(
          height: _height,
          child: Stack(children: <Widget>[
            const PositionedDirectional(
                start: 0,
                bottom: -8,
                child: LavkooSceneWidget(LavkooScene.van, size: 104)),
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: isUp ? 1 : 0),
                duration: LavkooMotion.isReducedByDevice(context)
                    ? Duration.zero
                    : LavkooMotion.grow,
                curve: LavkooMotion.open,
                builder: (BuildContext context, double up, _) => CustomPaint(
                  painter: _Bar(
                    up: up,
                    isRtl: Directionality.of(context) == TextDirection.rtl,
                    light: LavkooPalette.dark.text,
                    stripe: isUp
                        ? LavkooPalette.dark.success
                        : LavkooPalette.dark.warning,
                    road: LavkooPalette.dark.strongBorder,
                  ),
                ),
              ),
            ),
          ]),
        ),
      );
}

class _Bar extends CustomPainter {
  const _Bar(
      {required this.up,
      required this.isRtl,
      required this.light,
      required this.stripe,
      required this.road});

  final double up;
  final bool isRtl;
  final Color light;
  final Color stripe;
  final Color road;

  static const int _stripes = 7;

  @override
  void paint(Canvas canvas, Size size) {
    if (isRtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final double foot = size.height - 6;
    canvas.drawLine(
        Offset(0, foot),
        Offset(size.width, foot),
        Paint()
          ..color = road
          ..strokeWidth = 1.5);

    final Offset hinge = Offset(size.width - 22, foot - 42);
    canvas.drawRRect(
        RRect.fromLTRBR(hinge.dx - 5, hinge.dy - 6, hinge.dx + 5, foot,
            const Radius.circular(3)),
        Paint()..color = light);
    final double length = math.min(size.width * .42, 132);
    canvas
      ..save()
      ..translate(hinge.dx, hinge.dy)
      ..rotate(up * math.pi * .36)
      ..clipRRect(
          RRect.fromLTRBR(-length, -4.5, 8, 4.5, const Radius.circular(4)));
    for (int at = 0; at < _stripes; at++) {
      final double wide = (length + 8) / _stripes;
      canvas.drawRect(Rect.fromLTWH(-length + wide * at, -5, wide + .5, 10),
          Paint()..color = at.isEven ? stripe : light);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Bar old) => old.up != up || old.stripe != stripe;
}
