import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The paper tag that hangs on what is on sale, with what comes off its price.
class SaleTagWidget extends StatelessWidget {
  const SaleTagWidget(
      {super.key, required this.words, this.isQuiet = false, this.size = 15});

  final String words;

  /// Whether nothing comes off now, so that the tag is only an outline.
  final bool isQuiet;
  final double size;

  static const double _tilt = -.07;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Color colour = isQuiet ? palette.mutedText : palette.onBadge;

    return Transform.rotate(
      angle: Directionality.of(context) == TextDirection.rtl ? -_tilt : _tilt,
      child: CustomPaint(
        painter: _Tag(
            isRtl: Directionality.of(context) == TextDirection.rtl,
            ground: isQuiet ? palette.fill : palette.badge,
            hole: palette.surface),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
              size + 5, size * .3, size * .7, size * .3),
          child: Text(words,
              maxLines: 1,
              style: LavkooType.words(size, FontWeight.w800, colour)
                  .copyWith(height: 1.3)),
        ),
      ),
    );
  }
}

/// A strip with a pointed end and a hole for the thread in it.
class _Tag extends CustomPainter {
  const _Tag({required this.isRtl, required this.ground, required this.hole});

  final bool isRtl;
  final Color ground;
  final Color hole;

  @override
  void paint(Canvas canvas, Size size) {
    if (isRtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final double point = math.min(size.height * .42, 12);
    final Path tag = Path()
      ..moveTo(point, 0)
      ..lineTo(size.width - 5, 0)
      ..quadraticBezierTo(size.width, 0, size.width, 5)
      ..lineTo(size.width, size.height - 5)
      ..quadraticBezierTo(size.width, size.height, size.width - 5, size.height)
      ..lineTo(point, size.height)
      ..lineTo(0, size.height * .68)
      ..quadraticBezierTo(-2, size.height / 2, 0, size.height * .32)
      ..close();
    canvas
      ..drawPath(tag, Paint()..color = ground)
      ..drawCircle(
          Offset(point * .85, size.height / 2), 2.6, Paint()..color = hole);
  }

  @override
  bool shouldRepaint(_Tag old) =>
      old.isRtl != isRtl || old.ground != ground || old.hole != hole;
}
