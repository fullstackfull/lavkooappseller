import 'dart:ui';

/// Reads an outline drawn as the `d` of an SVG path, as far as our own drawings use it: M L H V C A and
/// Z, each with its small letter for steps counted from where the pen is.
Path lavkooOutline(String drawing) {
  final Path path = Path();
  final Iterator<RegExpMatch> parts = _parts.allMatches(drawing).iterator;
  String order = '';
  Offset pen = Offset.zero;
  Offset start = Offset.zero;

  double? read() {
    if (!parts.moveNext()) return null;
    final String part = parts.current[0]!;
    if (_order.hasMatch(part)) {
      order = part;
      return double.nan;
    }
    return double.parse(part);
  }

  double next() => read()!;

  double? first = read();
  while (first != null) {
    if (order == 'Z' || order == 'z') {
      path.close();
      pen = start;
      first = read();
      continue;
    }
    final double number = first.isNaN ? next() : first;
    final bool isStep = order == order.toLowerCase();
    final Offset from = isStep ? pen : Offset.zero;
    Offset point(double x) => from + Offset(x, next());

    switch (order.toUpperCase()) {
      case 'M':
        pen = start = point(number);
        path.moveTo(pen.dx, pen.dy);
        order = isStep ? 'l' : 'L';
      case 'L':
        pen = point(number);
        path.lineTo(pen.dx, pen.dy);
      case 'H':
        pen = Offset(from.dx + number, pen.dy);
        path.lineTo(pen.dx, pen.dy);
      case 'V':
        pen = Offset(pen.dx, from.dy + number);
        path.lineTo(pen.dx, pen.dy);
      case 'C':
        final Offset one = point(number);
        final Offset two = point(next());
        pen = point(next());
        path.cubicTo(one.dx, one.dy, two.dx, two.dy, pen.dx, pen.dy);
      case 'A':
        final Radius radius = Radius.elliptical(number, next());
        final double turn = next();
        final bool isLarge = next() == 1;
        final bool isClockwise = next() == 1;
        pen = point(next());
        path.arcToPoint(pen,
            radius: radius,
            rotation: turn,
            largeArc: isLarge,
            clockwise: isClockwise);
    }
    first = read();
  }

  return path;
}

final RegExp _parts =
    RegExp(r'[MLHVCAZmlhvcaz]|-?(?:\d+\.\d+|\.\d+|\d+)(?:e-?\d+)?');
final RegExp _order = RegExp('[A-Za-z]');
