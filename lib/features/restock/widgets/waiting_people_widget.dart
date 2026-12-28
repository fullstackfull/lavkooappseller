import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The buyers who wait for something, standing in a line: as many as there are, and where the line is longer than the
/// room its end fades out of sight. They step up once, one behind the other.
class WaitingPeopleWidget extends StatelessWidget {
  const WaitingPeopleWidget({super.key, required this.count});

  final int count;

  static const double _height = 26;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: LavkooMotion.isReducedByDevice(context)
            ? Duration.zero
            : const Duration(milliseconds: 560),
        curve: LavkooMotion.curve,
        builder: (BuildContext context, double arrived, _) => CustomPaint(
          size: const Size(double.infinity, _height),
          painter: _Line(
            count: count,
            arrived: arrived,
            first: palette.accent,
            others: palette.secondText,
            isRtl: Directionality.of(context) == TextDirection.rtl,
          ),
        ),
      ),
    );
  }
}

class _Line extends CustomPainter {
  const _Line({
    required this.count,
    required this.arrived,
    required this.first,
    required this.others,
    required this.isRtl,
  });

  final int count;
  final double arrived;
  final Color first;
  final Color others;
  final bool isRtl;

  static const double _step = 15;
  static const double _shoulders = 12;
  static const double _head = 3.6;

  @override
  void paint(Canvas canvas, Size size) {
    final int room = (size.width / _step).floor();
    final int standing = math.min(count, room);

    for (int place = 0; place < standing; place++) {
      final double here =
          (arrived * (standing + 2) - place).clamp(0, 1).toDouble();
      final bool isFading = count > room && place > standing - 5;
      final double sight = isFading ? (standing - place) / 5 : 1;
      final double from = place * _step + (1 - here) * _step;
      final double left = isRtl ? size.width - from - _shoulders : from;
      final Paint ink = Paint()
        ..color = (place == 0 ? first : others)
            .withValues(alpha: here * sight * (place == 0 ? 1 : .62));

      canvas
        ..drawCircle(
            Offset(left + _shoulders / 2, size.height - 19), _head, ink)
        ..drawRRect(
            RRect.fromRectAndCorners(
                Rect.fromLTWH(left, size.height - 13.5, _shoulders, 13.5),
                topLeft: const Radius.circular(6),
                topRight: const Radius.circular(6)),
            ink);
    }
  }

  @override
  bool shouldRepaint(_Line old) =>
      old.count != count ||
      old.arrived != arrived ||
      old.first != first ||
      old.others != others ||
      old.isRtl != isRtl;
}
