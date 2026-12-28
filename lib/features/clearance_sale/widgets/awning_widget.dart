import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The awning over the window of a shop: rolled out while the shop has something open, a rolled up
/// cloth otherwise.
class AwningWidget extends StatelessWidget {
  const AwningWidget({super.key, required this.isOut});

  final bool isOut;

  /// How far it hangs out at either side of the window.
  static const double overTheSides = 5;

  static const double _whole = 62;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: isOut ? 1 : 0),
      duration: LavkooMotion.isReducedByDevice(context)
          ? Duration.zero
          : LavkooMotion.grow,
      curve: LavkooMotion.open,
      builder: (BuildContext context, double out, _) => SizedBox(
        height: _whole,
        width: double.infinity,
        child: CustomPaint(
          painter: _Awning(
              out: out,
              cloth: LavkooPalette.dark.accent,
              stripe: LavkooLight.day.stage.first,
              shade: LavkooLight.day.stage.last),
        ),
      ),
    );
  }
}

class _Awning extends CustomPainter {
  const _Awning(
      {required this.out,
      required this.cloth,
      required this.stripe,
      required this.shade});

  /// How far it is rolled out, from nothing to one.
  final double out;
  final Color cloth;
  final Color stripe;
  final Color shade;

  static const double _roll = 14;
  static const Radius _end = Radius.circular(7);
  static const double _stripeWidth = 30;

  @override
  void paint(Canvas canvas, Size size) {
    final int stripes = math.max(5, (size.width / _stripeWidth).round() | 1);
    final double width = size.width / stripes;
    final double hem = _roll + (size.height - _roll - width / 2) * out;

    if (out > 0) _drawCloth(canvas, size, stripes, width, hem);
    canvas.drawRRect(
        RRect.fromLTRBAndCorners(0, 0, size.width, _roll,
            topLeft: _end, topRight: _end),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Color.lerp(cloth, Colors.white, .25)!,
              Color.lerp(cloth, shade, .55)!
            ],
          ).createShader(Rect.fromLTWH(0, 0, size.width, _roll)));
  }

  /// The stripes, each ending in a half round, and the shade they throw on the window.
  void _drawCloth(
      Canvas canvas, Size size, int stripes, double width, double hem) {
    final Rect shaded = Rect.fromLTRB(AwningWidget.overTheSides, hem,
        size.width - AwningWidget.overTheSides, size.height + width);
    canvas.drawRect(
        shaded,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              shade.withValues(alpha: .42 * out),
              shade.withValues(alpha: 0)
            ],
          ).createShader(shaded));
    for (int at = 0; at < stripes; at++) {
      final Rect strip = Rect.fromLTWH(at * width, 0, width + .4, hem);
      canvas.drawPath(
          Path()
            ..addRect(strip)
            ..addArc(
                Rect.fromCircle(
                    center: Offset(strip.left + width / 2, hem),
                    radius: width / 2),
                0,
                math.pi),
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: at.isEven
                  ? <Color>[Color.lerp(cloth, shade, .3)!, cloth]
                  : <Color>[shade, stripe],
            ).createShader(Rect.fromLTWH(0, 0, size.width, hem + width / 2)));
    }
  }

  @override
  bool shouldRepaint(_Awning old) =>
      old.out != out || old.cloth != cloth || old.stripe != stripe;
}
