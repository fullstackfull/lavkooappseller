import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_texture.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Where an order stands, as a fill that is told apart without its colour: powder, satin, gloss, cream,
/// and the closed emerald of what has arrived.
enum LavkooState {
  waiting(Icons.hourglass_empty_rounded),
  confirmed(Icons.check_circle_outline_rounded),
  prepared(Icons.inventory_2_outlined),
  onTheRoad(Icons.local_shipping_outlined),
  delivered(Icons.meeting_room_outlined),
  gone(Icons.close_rounded);

  const LavkooState(this.icon);

  /// Where the state is drawn larger than its mark.
  final IconData icon;

  static LavkooState ofOrder(String? status) => switch (status) {
        'confirmed' => confirmed,
        'processing' || 'processed' => prepared,
        'out_for_delivery' => onTheRoad,
        'delivered' => delivered,
        'canceled' || 'failed' || 'returned' => gone,
        _ => waiting,
      };
}

/// The small round mark of a [state]. A word always stands beside it.
class LavkooStateMark extends StatelessWidget {
  const LavkooStateMark(this.state, {super.key, this.size = 18});

  final LavkooState state;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(
          size: Size.square(size),
          painter: LavkooStatePainter(state, LavkooPalette.of(context)),
        ),
      );
}

class LavkooStatePainter extends CustomPainter {
  const LavkooStatePainter(this.state, this.palette);

  final LavkooState state;
  final LavkooPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset middle = size.center(Offset.zero);
    final double radius = size.shortestSide / 2;
    final Rect box = Rect.fromCircle(center: middle, radius: radius);
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    switch (state) {
      case LavkooState.waiting:
        canvas
          ..save()
          ..clipPath(Path()..addOval(box))
          ..drawColor(palette.accent.withValues(alpha: .16), BlendMode.srcOver);
        LavkooTexture.dots(canvas, box, palette.accent,
            step: size.width * .27, radius: size.width * .075);
        canvas
          ..restore()
          ..drawCircle(middle, radius - .75, line..color = palette.accent);
      case LavkooState.confirmed:
        canvas
          ..drawCircle(middle, radius,
              LavkooTexture.hatch(palette.accent, line: 1.8, step: 4.6))
          ..drawCircle(middle, radius - .75, line..color = palette.accent);
      case LavkooState.prepared:
        canvas
          ..drawCircle(
              middle,
              radius,
              Paint()
                ..shader = LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[palette.accentBright, palette.before],
                ).createShader(box))
          ..drawOval(
              Rect.fromCenter(
                  center: middle.translate(-radius * .28, -radius * .4),
                  width: radius * .7,
                  height: radius * .36),
              Paint()..color = Colors.white.withValues(alpha: .75));
      case LavkooState.onTheRoad:
        canvas.drawCircle(middle, radius, Paint()..color = palette.accent);
      case LavkooState.delivered:
        canvas
          ..drawCircle(middle, radius, Paint()..color = palette.successMark)
          ..drawPath(
              Path()
                ..moveTo(size.width * .29, size.height * .52)
                ..lineTo(size.width * .44, size.height * .67)
                ..lineTo(size.width * .72, size.height * .35),
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = size.width * .11
                ..strokeCap = StrokeCap.round
                ..strokeJoin = StrokeJoin.round
                ..color = palette.onPrimary);
      case LavkooState.gone:
        canvas
          ..drawCircle(middle, radius - .75, line..color = palette.errorMark)
          ..drawLine(
              middle.translate(-radius * .38, 0),
              middle.translate(radius * .38, 0),
              line
                ..strokeWidth = 1.8
                ..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(LavkooStatePainter old) =>
      old.state != state || old.palette != palette;
}
