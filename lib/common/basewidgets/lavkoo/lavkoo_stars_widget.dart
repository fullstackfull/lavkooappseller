import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What customers gave: five stars, lit exactly as far as the [rating] goes.
class LavkooStarsWidget extends StatelessWidget {
  const LavkooStarsWidget({super.key, required this.rating, this.size = 16});

  /// From 0 to 5.
  final double rating;

  /// The height of a star.
  final double size;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      label: '${(rating * 10).round() / 10} / 5',
      child: CustomPaint(
        size: Size(size * _Stars.count * _Stars.pace, size),
        painter: _Stars(
          part: (rating / _Stars.count).clamp(0, 1),
          lit: palette.accent,
          rest: palette.strongFill,
          isRtl: Directionality.of(context) == TextDirection.rtl,
        ),
      ),
    );
  }
}

class _Stars extends CustomPainter {
  const _Stars({
    required this.part,
    required this.lit,
    required this.rest,
    required this.isRtl,
  });

  static const int count = 5;

  /// From one star to the next, in stars.
  static const double pace = 1.16;

  final double part;
  final Color lit;
  final Color rest;
  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    final double step = size.width / count;
    final Path stars = Path();
    for (int star = 0; star < count; star++) {
      stars.addPath(_star(size.height), Offset(step * (star + .5), 0));
    }
    final double way = size.width * part;

    canvas
      ..drawPath(stars, Paint()..color = rest)
      ..save()
      ..clipRect(isRtl
          ? Rect.fromLTRB(size.width - way, 0, size.width, size.height)
          : Rect.fromLTRB(0, 0, way, size.height))
      ..drawPath(stars, Paint()..color = lit)
      ..restore();
  }

  /// Its points are a little round, as everything here is.
  static Path _star(double height) {
    final double outer = height / 2;
    final double inner = outer * .52;
    final Path star = Path();
    for (int point = 0; point < 10; point++) {
      final double turn = -math.pi / 2 + point * math.pi / 5;
      final double reach = point.isEven ? outer : inner;
      Offset at(double shift) => Offset(math.cos(turn + shift) * reach * .985,
          outer + math.sin(turn + shift) * reach * .985);
      if (point.isEven) {
        final Offset before = at(-.13);
        final Offset after = at(.13);
        final Offset tip =
            Offset(math.cos(turn) * reach, outer + math.sin(turn) * reach);
        point == 0
            ? star.moveTo(before.dx, before.dy)
            : star.lineTo(before.dx, before.dy);
        star.quadraticBezierTo(tip.dx, tip.dy, after.dx, after.dy);
      } else {
        final Offset bay = at(0);
        star.lineTo(bay.dx, bay.dy);
      }
    }
    return star..close();
  }

  @override
  bool shouldRepaint(_Stars old) =>
      old.part != part ||
      old.lit != lit ||
      old.rest != rest ||
      old.isRtl != isRtl;
}
