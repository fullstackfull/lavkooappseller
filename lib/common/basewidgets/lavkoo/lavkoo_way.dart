import 'package:flutter/material.dart';

/// A smooth way through points that never rises over the higher of two neighbours nor falls under the
/// lower one, so that a line never shows a figure that was not there.
Path lavkooWay(List<Offset> points) {
  final Path way = Path();
  for (int index = 0; index < points.length; index++) {
    final Offset point = points[index];
    if (index == 0) {
      way.moveTo(point.dx, point.dy);
      continue;
    }
    final Offset last = points[index - 1];
    final double middle = (last.dx + point.dx) / 2;
    way.cubicTo(middle, last.dy, middle, point.dy, point.dx, point.dy);
  }
  return way;
}
