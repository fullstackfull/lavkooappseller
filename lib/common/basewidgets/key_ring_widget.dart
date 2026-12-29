import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A role as its ring of keys: one key for each thing its holder may do. Without any it hangs empty.
class KeyRingWidget extends StatelessWidget {
  const KeyRingWidget({super.key, required this.keys, this.size = 92});

  final int keys;
  final double size;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return ExcludeSemantics(
      child: LavkooGrown(
        data: keys,
        painted: (LavkooGrowth growth) => _Ring(
          keys: keys,
          metal: keys == 0 ? palette.mutedText : palette.accent,
          shade: palette.accentBright,
          growth: growth,
        ),
        child: SizedBox.square(dimension: size),
      ),
    );
  }
}

class _Ring extends CustomPainter {
  _Ring({
    required this.keys,
    required this.metal,
    required this.shade,
    required this.growth,
  }) : super(repaint: growth.way);

  final int keys;
  final Color metal;
  final Color shade;
  final LavkooGrowth growth;

  static const double _widest = 2.5;
  static const double _between = .42;

  @override
  void paint(Canvas canvas, Size size) {
    final double wide = size.width;
    final Offset centre = Offset(wide / 2, wide * .29);
    final double round = wide * .19;
    final double spread = math.min(_widest, (keys - 1) * _between);

    canvas.save();
    canvas.translate(centre.dx, centre.dy);
    for (int at = 0; at < keys; at++) {
      final double grown = growth.of(at);
      final double turn = keys == 1 ? 0 : spread * (at / (keys - 1) - .5);
      canvas.save();
      canvas.rotate(-turn * grown);
      _key(canvas, wide, round, at.isEven ? metal : shade, grown);
      canvas.restore();
    }
    canvas.restore();

    canvas.drawCircle(
        centre,
        round,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = wide * .034
          ..color = metal);
  }

  /// A key that hangs from the ring by its bow.
  void _key(
      Canvas canvas, double wide, double from, Color colour, double grown) {
    final Paint paint = Paint()..color = colour.withValues(alpha: grown);
    final double bow = wide * .062;
    final double length = wide * .27;
    final double thick = wide * .032;
    final double neck = from + bow * 2;

    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addOval(Rect.fromCircle(center: Offset(0, from + bow), radius: bow))
        ..addOval(
            Rect.fromCircle(center: Offset(0, from + bow), radius: bow * .42)),
      paint,
    );
    canvas.drawRRect(
        RRect.fromLTRBR(-thick / 2, neck - 1, thick / 2, neck + length,
            Radius.circular(thick / 2)),
        paint);
    for (final double tooth in <double>[.72, .9]) {
      canvas.drawRect(
          Rect.fromLTWH(
              0, neck + length * tooth - thick / 2, wide * .058, thick * .9),
          paint);
    }
  }

  @override
  bool shouldRepaint(_Ring old) =>
      old.keys != keys || old.metal != metal || old.shade != shade;
}
