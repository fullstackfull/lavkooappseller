import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';

/// What the whole app lies on: the ground of the garden and its two fields of light. Painted once,
/// behind every page, and never blurred: three gradients are all it costs.
class LavkooGroundWidget extends StatelessWidget {
  const LavkooGroundWidget({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(children: <Widget>[
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: LavkooGroundPainter(
                  light: LavkooLight.of(context),
                  direction: Directionality.of(context)),
            ),
          ),
        ),
        child,
      ]);
}

class LavkooGroundPainter extends CustomPainter {
  const LavkooGroundPainter({required this.light, required this.direction});

  final LavkooLight light;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect page = Offset.zero & size;
    canvas.drawRect(
      page,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const <double>[0, .46, 1],
          colors: light.ground,
        ).createShader(page),
    );

    final double towardsEnd = direction == TextDirection.rtl ? .34 : .66;
    _field(canvas, page,
        colour: light.fieldAbove,
        middle: Offset(size.width * towardsEnd, -size.width * .28),
        reach: Size(size.width * 1.5, size.width * 1.02));
    _field(canvas, page,
        colour: light.fieldBelow,
        middle: Offset(
            size.width * (1 - towardsEnd), size.height + size.width * .24),
        reach: Size(size.width * 1.7, size.width * 1.3));
  }

  /// An ellipse of light that fades to nothing at its edge.
  static void _field(Canvas canvas, Rect page,
      {required Color colour, required Offset middle, required Size reach}) {
    canvas
      ..save()
      ..clipRect(page)
      ..translate(middle.dx, middle.dy)
      ..scale(1, reach.height / reach.width);
    final Rect circle =
        Rect.fromCircle(center: Offset.zero, radius: reach.width);
    canvas
      ..drawCircle(
        Offset.zero,
        reach.width,
        Paint()
          ..shader = RadialGradient(
                  colors: <Color>[colour, colour.withValues(alpha: 0)])
              .createShader(circle),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(LavkooGroundPainter old) =>
      old.light != light || old.direction != direction;
}
