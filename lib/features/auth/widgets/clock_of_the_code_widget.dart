import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How long it is until another code may be asked for: a ring that empties second by second round the time that is left.
class ClockOfTheCodeWidget extends StatelessWidget {
  const ClockOfTheCodeWidget(
      {super.key,
      required this.seconds,
      required this.whole,
      required this.words});

  final int seconds;
  final int whole;
  final String words;

  static const double _size = 62;

  String get _left =>
      '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 14,
        children: <Widget>[
          SizedBox.square(
            dimension: _size,
            child: CustomPaint(
              painter: _Ring(
                  part: whole == 0 ? 0 : (seconds / whole).clamp(0, 1),
                  empty: palette.fill,
                  full: palette.accent),
              child: Center(
                child: Text(_left,
                    textDirection: TextDirection.ltr,
                    style: LavkooType.figure(16,
                        weight: 600, color: palette.text)),
              ),
            ),
          ),
          Flexible(
            child: Text(words,
                style: LavkooType.note
                    .copyWith(fontSize: 15, color: palette.secondText)),
          ),
        ]);
  }
}

class _Ring extends CustomPainter {
  const _Ring({required this.part, required this.empty, required this.full});

  final double part;
  final Color empty;
  final Color full;

  static const double _width = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect round = (Offset.zero & size).deflate(_width / 2);
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = _width;
    canvas
      ..drawArc(round, 0, 2 * math.pi, false, line..color = empty)
      ..drawArc(
          round, -math.pi / 2, 2 * math.pi * part, false, line..color = full);
  }

  @override
  bool shouldRepaint(_Ring old) =>
      old.part != part || old.empty != empty || old.full != full;
}
