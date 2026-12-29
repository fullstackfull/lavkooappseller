import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/shipping/domain/way_of_charging.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Where the price of delivery hangs: on the parcel, on every bottle, or on each shelf.
class WayOfChargingPicture extends StatelessWidget {
  const WayOfChargingPicture(
      {super.key, required this.way, this.width = 132, this.isLit = true});

  final WayOfCharging way;
  final double width;
  final bool isLit;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(width, width * _Goods.shape.height / _Goods.shape.width),
        painter: _Goods(
          way: way,
          glass: palette.strongBorder,
          inside: isLit
              ? const <Color>[Color(0xFFE9C48F), Color(0xFFB9823F)]
              : <Color>[palette.mutedText, palette.mutedText],
          wood: isLit ? palette.accent : palette.mutedText,
          card: palette.fill,
          tag: isLit
              ? LavkooLight.sandLamp
              : <Color>[palette.mutedText, palette.mutedText],
          onTag: isLit ? LavkooLight.onSandLamp : palette.surface,
        ),
      ),
    );
  }
}

class _Goods extends CustomPainter {
  const _Goods({
    required this.way,
    required this.glass,
    required this.inside,
    required this.wood,
    required this.card,
    required this.tag,
    required this.onTag,
  });

  final WayOfCharging way;
  final Color glass;
  final List<Color> inside;
  final Color wood;
  final Color card;
  final List<Color> tag;
  final Color onTag;

  /// The room it is drawn in, before it is made as large as it is asked for.
  static const Size shape = Size(132, 92);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / shape.width);
    switch (way) {
      case WayOfCharging.order:
        _parcel(canvas);
      case WayOfCharging.product:
        _bottles(canvas);
      case WayOfCharging.category:
        _shelves(canvas);
    }
  }

  void _parcel(Canvas canvas) {
    _bottle(canvas, foot: const Offset(42, 60), width: 20, height: 40);
    _bottle(canvas, foot: const Offset(65, 60), width: 18, height: 50);
    _bottle(canvas, foot: const Offset(87, 60), width: 20, height: 36);

    final RRect box = RRect.fromRectAndRadius(
        const Rect.fromLTWH(24, 44, 82, 42), const Radius.circular(6));
    canvas
      ..drawRRect(box, Paint()..color = Color.alphaBlend(card, inside.last))
      ..drawRect(const Rect.fromLTWH(60, 44, 10, 42),
          Paint()..color = onTag.withValues(alpha: .16))
      ..drawRRect(box, _line(wood, 1.4));
    _tag(canvas,
        from: const Offset(104, 50), to: const Offset(117, 64), wide: 26);
  }

  void _bottles(Canvas canvas) {
    canvas.drawLine(
        const Offset(8, 78), const Offset(124, 78), _line(wood, 2.4));
    const List<(double, double, double)> stand = <(double, double, double)>[
      (28, 22, 46),
      (66, 20, 58),
      (104, 22, 42)
    ];
    for (final (double at, double width, double height) in stand) {
      _bottle(canvas, foot: Offset(at, 77), width: width, height: height);
      _tag(canvas,
          from: Offset(at + 2, 77 - height * .74),
          to: Offset(at + 12, 77 - height * .3),
          wide: 19);
    }
  }

  void _shelves(Canvas canvas) {
    for (final double board in const <double>[42, 86]) {
      _bottle(canvas, foot: Offset(26, board - 1), width: 17, height: 32);
      _bottle(canvas, foot: Offset(48, board - 1), width: 16, height: 25);
      _bottle(canvas, foot: Offset(70, board - 1), width: 17, height: 34);
      canvas.drawLine(Offset(8, board), Offset(124, board), _line(wood, 2.6));
    }
    _tag(canvas,
        from: const Offset(104, 43), to: const Offset(104, 56), wide: 26);
    _tag(canvas,
        from: const Offset(104, 12), to: const Offset(104, 24), wide: 26);
  }

  /// A bottle with its cap, a little more than half full.
  void _bottle(Canvas canvas,
      {required Offset foot, required double width, required double height}) {
    final double shoulder = height * .3;
    final Rect body = Rect.fromLTRB(foot.dx - width / 2,
        foot.dy - height + shoulder, foot.dx + width / 2, foot.dy);
    final RRect glassBody =
        RRect.fromRectAndRadius(body, const Radius.circular(4.5));
    final Rect full = Rect.fromLTRB(
            body.left, body.top + body.height * .4, body.right, body.bottom)
        .deflate(2);

    canvas
      ..drawRRect(glassBody, Paint()..color = card)
      ..drawRRect(
          RRect.fromRectAndRadius(full, const Radius.circular(3)),
          Paint()
            ..shader = LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: inside)
                .createShader(full))
      ..drawRRect(glassBody, _line(glass, 1.2))
      ..drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(
                  center: Offset(foot.dx, body.top - shoulder * .5),
                  width: width * .46,
                  height: shoulder),
              const Radius.circular(2)),
          Paint()..color = wood);
  }

  /// The price on its string.
  void _tag(Canvas canvas,
      {required Offset from, required Offset to, required double wide}) {
    canvas.drawLine(from, to, _line(wood, 1));
    canvas
      ..save()
      ..translate(to.dx, to.dy)
      ..rotate((from.dx - to.dx) * math.pi / 180);
    final Rect card = Rect.fromLTWH(-wide / 2, 0, wide, wide * .6);
    canvas
      ..drawRRect(
          RRect.fromRectAndRadius(card, Radius.circular(wide * .16)),
          Paint()
            ..shader = LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: tag)
                .createShader(card))
      ..drawCircle(Offset(0, wide * .13), wide * .05, Paint()..color = onTag)
      ..drawLine(Offset(-wide * .26, wide * .38),
          Offset(wide * .26, wide * .38), _line(onTag, wide * .085))
      ..restore();
  }

  Paint _line(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round;

  @override
  bool shouldRepaint(_Goods old) =>
      old.way != way ||
      old.glass != glass ||
      old.wood != wood ||
      old.card != card ||
      old.onTag != onTag ||
      !listEquals(old.inside, inside) ||
      !listEquals(old.tag, tag);
}
