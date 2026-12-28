import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_texture.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// What stands on the shelf as one glass: what orders hold lies hatched at its bottom, and the level goes to what is
/// typed while a dotted line keeps the level it has now.
class PlatformStockGlass extends StatelessWidget {
  const PlatformStockGlass(
      {super.key, required this.now, required this.held, this.wanted});

  final int now;
  final int held;
  final int? wanted;

  static const double _height = 148;
  static const double _width = 92;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int level = math.max(0, wanted ?? now);
    final int most = <int>[now, held, level, 1].reduce(math.max);
    final bool isTooLow = level < held;

    return ExcludeSemantics(
      child: SizedBox(
        width: _width,
        height: _height,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: level / most),
          duration: LavkooMotion.isReducedByDevice(context)
              ? Duration.zero
              : LavkooMotion.grow,
          curve: LavkooMotion.travel,
          builder: (BuildContext context, double level, _) => CustomPaint(
            painter: _Glass(
              level: level,
              before: math.max(0, now) / most,
              held: held / most,
              fluid: isTooLow ? palette.error : palette.success,
              edge: palette.strongBorder,
              cap: palette.accent,
              glass: palette.surfaceAlt,
              ink: palette.text,
            ),
          ),
        ),
      ),
    );
  }
}

class _Glass extends CustomPainter {
  const _Glass(
      {required this.level,
      required this.before,
      required this.held,
      required this.fluid,
      required this.edge,
      required this.cap,
      required this.glass,
      required this.ink});

  final double level;
  final double before;
  final double held;
  final Color fluid;
  final Color edge;
  final Color cap;
  final Color glass;
  final Color ink;

  static const double _neck = 34;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect body = RRect.fromLTRBR(
        1, _neck, size.width - 1, size.height - 1, const Radius.circular(18));
    final double middle = size.width / 2;
    canvas
      ..drawRRect(
          RRect.fromLTRBR(
              middle - 15, 0, middle + 15, 22, const Radius.circular(4)),
          Paint()..color = cap)
      ..drawRect(Rect.fromLTRB(middle - 10, 22, middle + 10, _neck),
          Paint()..color = glass)
      ..drawRRect(body, Paint()..color = glass);

    const double room = 12;
    final double tall = body.height - room;
    double heightOf(double part) => size.height - 1 - tall * part;
    canvas
      ..save()
      ..clipRRect(body);
    final Rect filled =
        Rect.fromLTRB(0, heightOf(level), size.width, size.height);
    canvas.drawRect(
        filled,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[fluid.withValues(alpha: .62), fluid],
          ).createShader(filled.isEmpty ? Offset.zero & size : filled));
    if (held > 0) {
      final double line = heightOf(held);
      final Paint hatch = Paint()
        ..color = glass.withValues(alpha: .55)
        ..strokeWidth = 1.4;
      canvas
        ..save()
        ..clipRect(Rect.fromLTRB(0, line, size.width, size.height));
      for (double at = -size.height; at < size.width; at += 8) {
        canvas.drawLine(
            Offset(at, size.height), Offset(at + size.height, 0), hatch);
      }
      canvas
        ..restore()
        ..drawLine(
            Offset(0, line), Offset(size.width, line), hatch..color = glass);
    }
    canvas.restore();
    if (before != level) {
      final double was = heightOf(before);
      LavkooTexture.broken(
          canvas,
          Path()
            ..moveTo(3, was)
            ..lineTo(size.width - 3, was),
          ink);
    }
    canvas.drawRRect(
        body,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = edge);
  }

  @override
  bool shouldRepaint(_Glass old) =>
      old.level != level ||
      old.before != before ||
      old.held != held ||
      old.fluid != fluid;
}
