import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The wax on a letter with something pressed into it: a sign, or how many letters wait. Without [wax] it is the place where the seal
/// will be. A new one is pressed on.
class LavkooSealWidget extends StatelessWidget {
  const LavkooSealWidget(
      {super.key, required this.child, this.wax, this.size = 52});

  /// Takes its colour from the wax it stands in.
  final Widget child;
  final Color? wax;
  final double size;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Color? wax = this.wax;
    final Color ink = wax == null
        ? palette.mutedText
        : ThemeData.estimateBrightnessForColor(wax) == Brightness.dark
            ? Colors.white
            : LavkooPalette.light.text;

    return TweenAnimationBuilder<double>(
      key: ValueKey<Color?>(wax),
      tween: Tween<double>(
          begin:
              wax == null || LavkooMotion.isReducedByDevice(context) ? 1 : 1.35,
          end: 1),
      duration: LavkooMotion.lightOut,
      curve: LavkooMotion.curve,
      builder: (_, double pressed, Widget? child) =>
          Transform.scale(scale: pressed, child: child),
      child: CustomPaint(
        painter: _Wax(wax: wax, line: palette.strongBorder, ink: ink),
        child: SizedBox.square(
          dimension: size,
          child: IconTheme(
            data: IconThemeData(size: size * .42, color: ink),
            child: DefaultTextStyle(
                style: LavkooType.words(size * .38, FontWeight.w800, ink)
                    .copyWith(height: 1),
                child: Center(child: child)),
          ),
        ),
      ),
    );
  }
}

class _Wax extends CustomPainter {
  const _Wax({required this.wax, required this.line, required this.ink});

  final Color? wax;
  final Color line;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset middle = size.center(Offset.zero);
    final double radius = size.width / 2;

    if (wax == null) {
      final Paint dots = Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;
      for (int at = 0; at < 20; at++) {
        canvas.drawArc(Rect.fromCircle(center: middle, radius: radius - 5),
            at * math.pi / 10, math.pi / 20, false, dots);
      }
      return;
    }

    // Wax runs out unevenly under the press.
    final Path blot = Path();
    for (int at = 0; at <= 72; at++) {
      final double angle = at * math.pi / 36;
      final double reach = radius *
          (.93 + .045 * math.sin(angle * 5 + .6) + .03 * math.sin(angle * 9));
      final Offset edge = middle + Offset.fromDirection(angle, reach);
      at == 0 ? blot.moveTo(edge.dx, edge.dy) : blot.lineTo(edge.dx, edge.dy);
    }
    canvas
      ..drawShadow(blot, Colors.black, 2.5, false)
      ..drawPath(blot, Paint()..color = wax!)
      ..drawCircle(
          middle,
          radius * .7,
          Paint()
            ..color = ink.withValues(alpha: .4)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2);
  }

  @override
  bool shouldRepaint(_Wax old) =>
      old.wax != wax || old.line != line || old.ink != ink;
}

/// The flap of an envelope: two folds from its corners down to the place of the seal.
class LavkooFlap extends CustomPainter {
  const LavkooFlap(
      {required this.fill,
      required this.line,
      required this.depth,
      this.corner = 14});

  final Color fill;
  final Color line;

  /// How far the point of the flap comes down.
  final double depth;
  final double corner;

  @override
  void paint(Canvas canvas, Size size) {
    final double middle = size.width / 2;
    final double point = depth * .3;
    final Path flap = Path()
      ..moveTo(0, corner)
      ..arcToPoint(Offset(corner, 0), radius: Radius.circular(corner))
      ..lineTo(size.width - corner, 0)
      ..arcToPoint(Offset(size.width, corner), radius: Radius.circular(corner))
      ..lineTo(middle + point, depth)
      ..quadraticBezierTo(middle, depth * 1.17, middle - point, depth)
      ..close();
    canvas
      ..drawPath(flap, Paint()..color = fill)
      ..drawPath(
          flap,
          Paint()
            ..color = line
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1);
  }

  @override
  bool shouldRepaint(LavkooFlap old) =>
      old.fill != fill || old.line != line || old.depth != depth;
}
