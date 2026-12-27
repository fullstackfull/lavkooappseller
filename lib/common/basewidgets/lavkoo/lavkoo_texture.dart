import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// The fills that tell a state without its colour.
abstract final class LavkooTexture {
  /// "Not in the hand yet": the rest of the way to a goal, cash on delivery, what is sold out.
  static Paint hatch(Color colour, {double line = 2, double step = 7}) =>
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(step * .7071, step * .7071),
          <Color>[
            colour,
            colour,
            colour.withValues(alpha: 0),
            colour.withValues(alpha: 0),
          ],
          <double>[0, line / step, line / step, 1],
          TileMode.repeated,
        );

  /// "Not travelled yet". Powder.
  static void dots(Canvas canvas, Rect box, Color colour,
      {double step = 5, double radius = 1.1}) {
    final Paint paint = Paint()..color = colour;
    int row = 0;
    for (double y = box.top + step / 2; y < box.bottom; y += step * .87) {
      final double shift = row++ % 2 * step / 2;
      for (double x = box.left + step / 2 + shift; x < box.right; x += step) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }
}
