import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The way a product takes back to the shop: from the door of the customer, round the bend where the shop agrees, to the
/// money paid back. What was travelled is a line, what lies ahead is dotted.
class PlatformWayBack extends StatelessWidget {
  const PlatformWayBack({super.key, required this.status});

  /// The server's word. One the app has not heard of has not left the door.
  final String status;

  static const double _height = 46;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isTurnedDown = status == 'rejected';

    return ExcludeSemantics(
      child: SizedBox(
        height: _height,
        child: CustomPaint(
          painter: _WayBack(
            travelled: switch (status) {
              'refunded' => 1,
              'approved' => .5,
              'rejected' => .26,
              _ => 0,
            },
            isTurnedDown: isTurnedDown,
            isRtl: Directionality.of(context) == TextDirection.rtl,
            line: isTurnedDown ? palette.error : palette.accent,
            ahead: palette.mutedText,
            ground: palette.surface,
          ),
        ),
      ),
    );
  }
}

class _WayBack extends CustomPainter {
  const _WayBack(
      {required this.travelled,
      required this.isTurnedDown,
      required this.isRtl,
      required this.line,
      required this.ahead,
      required this.ground});

  final double travelled;
  final bool isTurnedDown;
  final bool isRtl;
  final Color line;
  final Color ahead;
  final Color ground;

  static const double _stop = 6;

  @override
  void paint(Canvas canvas, Size size) {
    if (isRtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final double low = size.height - _stop - 2;
    const double high = _stop + 2;
    final Path way = Path()
      ..moveTo(size.width - _stop - 2, high)
      ..cubicTo(
          size.width * .72, high, size.width * .7, low, size.width * .5, low)
      ..cubicTo(size.width * .3, low, size.width * .28, high, _stop + 2, high);
    final ui.PathMetric whole = way.computeMetrics().first;
    final Paint pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    for (double at = whole.length * travelled; at < whole.length; at += 8) {
      canvas.drawCircle(
          whole.getTangentForOffset(at)!.position, 1.1, Paint()..color = ahead);
    }
    canvas.drawPath(
        whole.extractPath(0, whole.length * travelled), pen..color = line);
    for (final double stop in const <double>[0, .5, 1]) {
      final Offset place =
          whole.getTangentForOffset(whole.length * stop)!.position;
      final bool isReached = stop <= travelled;
      canvas.drawCircle(
          place, _stop, Paint()..color = isReached ? line : ground);
      canvas.drawCircle(
          place,
          _stop,
          pen
            ..strokeWidth = 1.6
            ..color = isReached ? line : ahead);
    }
    if (isTurnedDown) {
      final Offset end =
          whole.getTangentForOffset(whole.length * travelled)!.position;
      pen
        ..strokeWidth = 2.5
        ..color = line;
      canvas
        ..drawLine(end.translate(-6, -6), end.translate(6, 6), pen)
        ..drawLine(end.translate(6, -6), end.translate(-6, 6), pen);
    }
  }

  @override
  bool shouldRepaint(_WayBack old) =>
      old.travelled != travelled || old.line != line || old.ground != ground;
}
