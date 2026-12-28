import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_texture.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The key another system carries, lying across its card. On its shaft stands how it begins, which is all
/// that anybody can read of it again; one that opens nothing any more is dull and hatched.
class KeyOfASystemWidget extends StatelessWidget {
  const KeyOfASystemWidget(
      {super.key, required this.begins, required this.isUsable});

  final String begins;
  final bool isUsable;

  static const double _tall = 52;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: CustomPaint(
        painter: _Key(
            isUsable: isUsable,
            metal: isUsable
                ? LavkooLight.lampOf(LavkooLight.sandLamp)
                : LinearGradient(
                    colors: <Color>[palette.strongFill, palette.strongFill]),
            hatch: palette.strongBorder),
        child: SizedBox(
          height: _tall,
          child: Padding(
            padding: const EdgeInsets.only(left: 64, right: 48, bottom: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('$begins ••••••',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LavkooType.words(13, FontWeight.w700,
                      isUsable ? LavkooLight.onSandLamp : palette.secondText)),
            ),
          ),
        ),
      ),
    );
  }
}

class _Key extends CustomPainter {
  const _Key(
      {required this.isUsable, required this.metal, required this.hatch});

  final bool isUsable;
  final Gradient metal;
  final Color hatch;

  @override
  void paint(Canvas canvas, Size size) {
    const double bow = 23;
    const Offset centre = Offset(bow, 20);
    final double end = size.width;

    final Path shape = Path()
      ..addOval(Rect.fromCircle(center: centre, radius: bow))
      ..addRRect(
          RRect.fromLTRBR(bow * 1.7, 7, end, 33, const Radius.circular(9)))
      ..addRRect(
          RRect.fromLTRBR(end - 36, 28, end - 25, 46, const Radius.circular(3)))
      ..addRRect(
          RRect.fromLTRBR(end - 18, 28, end - 7, 42, const Radius.circular(3)));
    final Path key = Path.combine(PathOperation.difference, shape,
        Path()..addOval(Rect.fromCircle(center: centre, radius: 8)));

    canvas.drawPath(
        key, Paint()..shader = metal.createShader(Offset.zero & size));
    if (!isUsable) canvas.drawPath(key, LavkooTexture.hatch(hatch, line: 1));
  }

  @override
  bool shouldRepaint(_Key old) =>
      old.isUsable != isUsable || old.metal != metal || old.hatch != hatch;
}
