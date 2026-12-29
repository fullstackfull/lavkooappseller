import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A slip on the spike of the counter: the spike comes down in front of it, goes in through its hole and comes out under
/// it. It has its point over the first slip and its foot under the last one.
class SpikeWidget extends StatelessWidget {
  const SpikeWidget({
    super.key,
    required this.child,
    required this.isOnTop,
    required this.isLast,
  });

  final Widget child;
  final bool isOnTop;
  final bool isLast;

  /// What a slip leaves free for the spike at its start.
  static const double room = 56;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    _Spike spike({required bool isInFront}) => _Spike(
          isInFront: isInFront,
          hasPoint: isOnTop,
          hasFoot: isLast,
          isRtl: Directionality.of(context) == TextDirection.rtl,
          steel: palette.mutedText,
          hole: palette.background,
        );

    return CustomPaint(
      painter: spike(isInFront: false),
      foregroundPainter: spike(isInFront: true),
      child: Padding(
        padding: const EdgeInsets.only(top: _Spike.over, bottom: _Spike.under),
        child: child,
      ),
    );
  }
}

class _Spike extends CustomPainter {
  const _Spike({
    required this.isInFront,
    required this.hasPoint,
    required this.hasFoot,
    required this.isRtl,
    required this.steel,
    required this.hole,
  });

  static const double over = 14;
  static const double under = 4;
  static const double _fromTheStart = 28;
  static const double _holeUnderTheEdge = 26;
  static const double _thick = 3;

  final bool isInFront;
  final bool hasPoint;
  final bool hasFoot;
  final bool isRtl;
  final Color steel;
  final Color hole;

  @override
  void paint(Canvas canvas, Size size) {
    final double x = isRtl ? size.width - _fromTheStart : _fromTheStart;
    final Paint metal = Paint()..color = steel;
    if (!isInFront) return _comesOut(canvas, size, x, metal);

    const double holeAt = over + _holeUnderTheEdge;
    canvas
      ..drawCircle(Offset(x, holeAt), 7, Paint()..color = hole)
      ..drawCircle(
          Offset(x, holeAt),
          7,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = steel.withValues(alpha: .5))
      ..drawPath(
          _down(x, hasPoint ? 0 : -1, holeAt, isPointed: hasPoint), metal);
  }

  void _comesOut(Canvas canvas, Size size, double x, Paint metal) {
    canvas.drawRect(
        Rect.fromLTRB(x - _thick / 2, over + _holeUnderTheEdge, x + _thick / 2,
            size.height + (hasFoot ? 12 : 0)),
        metal);
    if (hasFoot) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(
                  center: Offset(x, size.height + 14), width: 40, height: 7),
              const Radius.circular(4)),
          metal);
    }
  }

  static Path _down(double x, double from, double to,
          {required bool isPointed}) =>
      Path()
        ..moveTo(x, from)
        ..lineTo(x + _thick / 2, from + (isPointed ? 9 : 0))
        ..lineTo(x + _thick / 2, to)
        ..lineTo(x - _thick / 2, to)
        ..lineTo(x - _thick / 2, from + (isPointed ? 9 : 0))
        ..close();

  @override
  bool shouldRepaint(_Spike old) =>
      old.hasPoint != hasPoint ||
      old.hasFoot != hasFoot ||
      old.isRtl != isRtl ||
      old.steel != steel ||
      old.hole != hole;
}
