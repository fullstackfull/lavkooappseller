import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A corner that is really cut out of a pane, so that one to three round buttons lie in the hole.
@immutable
class LavkooCut {
  const LavkooCut({
    this.corner = AlignmentDirectional.topEnd,
    this.buttons = 1,
    this.button = 48,
    this.gap = 8,
  }) : assert(buttons > 0 && buttons < 4, 'a pane is not a comb');

  /// One of the four corners: [AlignmentDirectional.topEnd], `topStart`, `bottomEnd`, `bottomStart`.
  final AlignmentDirectional corner;
  final int buttons;

  /// The width of a button in the hole, and the room between it and the edge of the hole.
  final double button;
  final double gap;

  /// How far the hole reaches along the edge of the pane.
  double get reach => buttons * button + (buttons - 1) * gap + gap;

  @override
  bool operator ==(Object other) =>
      other is LavkooCut &&
      other.corner == corner &&
      other.buttons == buttons &&
      other.button == button &&
      other.gap == gap;

  @override
  int get hashCode => Object.hash(corner, buttons, button, gap);
}

/// The outline of a pane with round corners and, where [cut] is given, a hole in one of them whose
/// edges run into the sides of the pane without a kink.
class LavkooCutBorder extends OutlinedBorder {
  const LavkooCutBorder({required this.radius, this.cut, super.side});

  final double radius;
  final LavkooCut? cut;

  /// The radius with which the hole runs out into a side, and the one between two buttons.
  static const double _runOut = 16;
  static const double _saddle = 7;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final LavkooCut? cut = this.cut;
    final RRect whole = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    if (cut == null) return Path()..addRRect(whole);

    final Alignment corner =
        cut.corner.resolve(textDirection ?? TextDirection.ltr);

    return _Outline(rect.size, radius, cut, corner).path.shift(rect.topLeft);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    canvas.drawPath(
        getOuterPath(rect, textDirection: textDirection), side.toPaint());
  }

  @override
  LavkooCutBorder copyWith({BorderSide? side}) =>
      LavkooCutBorder(radius: radius, cut: cut, side: side ?? this.side);

  @override
  LavkooCutBorder scale(double t) => LavkooCutBorder(
      radius: radius * t, cut: t == 0 ? null : cut, side: side.scale(t));

  @override
  bool operator ==(Object other) =>
      other is LavkooCutBorder &&
      other.radius == radius &&
      other.cut == cut &&
      other.side == side;

  @override
  int get hashCode => Object.hash(radius, cut, side);
}

/// Walks round the pane clockwise from its upper left corner.
class _Outline {
  _Outline(this.size, this.radius, this.cut, Alignment corner)
      : _cutAt = corner.y < 0 ? (corner.x < 0 ? 0 : 1) : (corner.x > 0 ? 2 : 3);

  final Size size;
  final double radius;
  final LavkooCut cut;

  /// The corners are counted clockwise from the upper left one.
  final int _cutAt;

  static const List<Offset> _along = <Offset>[
    Offset(1, 0),
    Offset(0, 1),
    Offset(-1, 0),
    Offset(0, -1),
  ];

  /// From a side straight into the pane.
  static const List<Offset> _into = <Offset>[
    Offset(0, 1),
    Offset(-1, 0),
    Offset(0, -1),
    Offset(1, 0),
  ];

  List<Offset> get _corners => <Offset>[
        Offset.zero,
        Offset(size.width, 0),
        Offset(size.width, size.height),
        Offset(0, size.height),
      ];

  Path get path {
    final Path outline = Path();
    for (int at = 0; at < 4; at++) {
      at == _cutAt ? _bite(outline, at) : _round(outline, at);
    }
    return outline..close();
  }

  void _goTo(Path outline, Offset point, int corner) => corner == 0
      ? outline.moveTo(point.dx, point.dy)
      : outline.lineTo(point.dx, point.dy);

  void _round(Path outline, int at) {
    final double corner = math.min(radius, size.shortestSide / 2);
    final int arriving = (at + 3) % 4;
    _goTo(outline, _corners[at] - _along[arriving] * corner, at);
    outline.arcToPoint(_corners[at] + _along[at] * corner,
        radius: Radius.circular(corner));
  }

  void _bite(Path outline, int at) {
    final int arriving = (at + 3) % 4;
    final Offset corner = _corners[at];
    final List<Offset> buttons = _buttons(at);
    final double bite = cut.button / 2 + cut.gap;
    const double runOut = LavkooCutBorder._runOut;
    const double saddle = LavkooCutBorder._saddle;
    final double onLine = bite / (bite + runOut);

    double along(Offset point, Offset way) =>
        (point.dx - corner.dx) * way.dx + (point.dy - corner.dy) * way.dy;
    double run(Offset button, Offset inward) => math.sqrt(math.max(
        0,
        math.pow(bite + runOut, 2) -
            math.pow(along(button, inward) - runOut, 2)));

    final double leaves = along(buttons.first, _along[arriving]) -
        run(buttons.first, _into[arriving]);
    final double comesBack =
        along(buttons.last, _along[at]) + run(buttons.last, _into[at]);
    final Offset from = corner + _along[arriving] * leaves;
    final Offset to = corner + _along[at] * comesBack;
    final Offset firstFillet = from + _into[arriving] * runOut;
    final Offset lastFillet = to + _into[at] * runOut;

    _goTo(outline, from, at);
    outline.arcToPoint(Offset.lerp(buttons.first, firstFillet, onLine)!,
        radius: const Radius.circular(runOut));

    Offset here = Offset.lerp(buttons.first, firstFillet, onLine)!;
    void biteTo(Offset button, Offset point) {
      final double turn =
          ((here - button).direction - (point - button).direction) %
              (2 * math.pi);
      outline.arcToPoint(point,
          radius: Radius.circular(bite),
          clockwise: false,
          largeArc: turn > math.pi);
      here = point;
    }

    for (int index = 0; index < buttons.length - 1; index++) {
      final Offset one = buttons[index];
      final Offset other = buttons[index + 1];
      final double apart = (other - one).distance;
      final Offset across = Offset(-(other - one).dy, (other - one).dx) / apart;
      final Offset peak = (one + other) / 2 +
          across *
              math.sqrt(math.max(
                  0, math.pow(bite + saddle, 2) - math.pow(apart / 2, 2)));
      final double onPeak = bite / (bite + saddle);
      biteTo(one, Offset.lerp(one, peak, onPeak)!);
      final Offset next = Offset.lerp(other, peak, onPeak)!;
      outline.arcToPoint(next, radius: const Radius.circular(saddle));
      here = next;
    }
    biteTo(buttons.last, Offset.lerp(buttons.last, lastFillet, onLine)!);
    outline.arcToPoint(to, radius: const Radius.circular(runOut));
  }

  /// The middles of the buttons, in the order the outline comes past them.
  List<Offset> _buttons(int at) {
    final bool isLeft = at == 0 || at == 3;
    final double y = at < 2 ? cut.button / 2 : size.height - cut.button / 2;
    final List<Offset> buttons = <Offset>[
      for (int index = 0; index < cut.buttons; index++)
        Offset(
            isLeft
                ? cut.button / 2 + index * (cut.button + cut.gap)
                : size.width - cut.button / 2 - index * (cut.button + cut.gap),
            y),
    ];
    return at == 1 || at == 3 ? buttons.reversed.toList() : buttons;
  }
}
