import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How the road goes on from one mark to the next.
enum LavkooRoadOn { travelled, ahead, ends }

/// One of several things that stand under each other beside a road that runs down the page: its [mark] on
/// the road and what is said about it.
class LavkooWaysideWidget extends StatelessWidget {
  const LavkooWaysideWidget({
    super.key,
    required this.mark,
    required this.child,
    this.on = LavkooRoadOn.travelled,
    this.markSize = 32,
  });

  final Widget mark;
  final Widget child;
  final LavkooRoadOn on;
  final double markSize;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Stack(children: <Widget>[
      if (on != LavkooRoadOn.ends)
        PositionedDirectional(
          start: 0,
          top: markSize + 3,
          bottom: 1,
          width: markSize,
          child: CustomPaint(
              painter: _Down(
                  color: palette.accent,
                  isDotted: on == LavkooRoadOn.ahead,
                  rest: palette.mutedText)),
        ),
      PositionedDirectional(
          start: 0,
          top: 0,
          width: markSize,
          height: markSize,
          child: Center(child: mark)),
      ConstrainedBox(
        constraints: BoxConstraints(
            minHeight: markSize + (on == LavkooRoadOn.ends ? 0 : 20)),
        child: Padding(
          padding: EdgeInsetsDirectional.only(
              start: markSize + 14,
              top: 5,
              bottom: on == LavkooRoadOn.ends ? 5 : 18),
          child: child,
        ),
      ),
    ]);
  }
}

class _Down extends CustomPainter {
  const _Down(
      {required this.color, required this.isDotted, required this.rest});

  final Color color;
  final bool isDotted;
  final Color rest;

  @override
  void paint(Canvas canvas, Size size) {
    final double middle = size.width / 2;
    if (!isDotted) {
      canvas.drawLine(
          Offset(middle, 0),
          Offset(middle, size.height),
          Paint()
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round
            ..color = color.withValues(alpha: .6));
      return;
    }
    for (double y = 2; y < size.height; y += 7) {
      canvas.drawCircle(Offset(middle, y), 1.4, Paint()..color = rest);
    }
  }

  @override
  bool shouldRepaint(_Down old) =>
      old.color != color || old.isDotted != isDotted || old.rest != rest;
}
