import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_texture.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A bottle somebody was asked to look into. While the answer is awaited its level is only dotted, with the question on
/// it; once it came the bottle is ticked.
class PlatformAskedBottle extends StatelessWidget {
  const PlatformAskedBottle(
      {super.key, required this.isWaiting, this.height = 86});

  final bool isWaiting;
  final double height;

  static const double _slim = .62;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return ExcludeSemantics(
      child: SizedBox(
        width: height * _slim,
        height: height,
        child: CustomPaint(
          painter: _Bottle(
            isWaiting: isWaiting,
            edge: isWaiting ? palette.accent : palette.success,
            glass: palette.surfaceAlt,
          ),
          child: Padding(
            padding: EdgeInsets.only(top: height * .28),
            child: Center(
              child: isWaiting
                  ? Text('?',
                      textScaler: TextScaler.noScaling,
                      style: LavkooType.figure(height * .36,
                          weight: 300, color: palette.accent))
                  : Icon(Icons.check_rounded,
                      size: height * .34, color: palette.success),
            ),
          ),
        ),
      ),
    );
  }
}

class _Bottle extends CustomPainter {
  const _Bottle(
      {required this.isWaiting, required this.edge, required this.glass});

  final bool isWaiting;
  final Color edge;
  final Color glass;

  @override
  void paint(Canvas canvas, Size size) {
    final double shoulder = size.height * .27;
    final double neck = size.width * .3;
    final RRect body = RRect.fromLTRBR(1, shoulder, size.width - 1,
        size.height - 1, Radius.circular(size.width * .2));
    final Path bottle = Path()
      ..addRRect(body)
      ..addRRect(RRect.fromLTRBR((size.width - neck) / 2, 1,
          (size.width + neck) / 2, shoulder - 3, const Radius.circular(3)));
    canvas.drawPath(bottle, Paint()..color = glass);
    if (isWaiting) {
      LavkooTexture.broken(canvas, bottle, edge);
    } else {
      canvas.drawPath(
          bottle,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = edge);
    }
  }

  @override
  bool shouldRepaint(_Bottle old) =>
      old.isWaiting != isWaiting || old.edge != edge || old.glass != glass;
}
