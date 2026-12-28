import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_texture.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// Tags of the sale on their cord, with what follows for buyers under them. They swing down lit when the sale goes on, and
/// hang loose and empty when a product leaves it.
class LavkooSaleTagsWidget extends StatelessWidget {
  const LavkooSaleTagsWidget(
      {super.key, required this.tags, required this.isOn, required this.words});

  final int tags;
  final bool isOn;
  final String words;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ExcludeSemantics(
            child: SizedBox(
              height: 104,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: 1),
                duration: LavkooMotion.isReducedByDevice(context)
                    ? Duration.zero
                    : LavkooMotion.grow,
                curve: LavkooMotion.travel,
                builder: (BuildContext context, double hung, _) => CustomPaint(
                  painter: _Tags(
                    tags: tags,
                    hung: hung,
                    cord: palette.accent,
                    fill: isOn ? palette.badge : null,
                    edge: isOn ? palette.accent : palette.mutedText,
                    sign: isOn ? LavkooLight.onSandLamp : palette.mutedText,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(words,
              style: LavkooType.words(15, FontWeight.w500, palette.mutedText)
                  .copyWith(height: 1.6)),
        ]);
  }
}

class _Tags extends CustomPainter {
  const _Tags(
      {required this.tags,
      required this.hung,
      required this.cord,
      required this.fill,
      required this.edge,
      required this.sign});

  final int tags;

  /// How far they have come to rest.
  final double hung;
  final Color cord;
  final Color? fill;
  final Color edge;
  final Color sign;

  static const double _every = 78;

  @override
  void paint(Canvas canvas, Size size) {
    final double middle = size.width / 2;
    final double half = _every * (tags - 1) / 2 + 60;
    canvas.drawPath(
        Path()
          ..moveTo(middle - half, 6)
          ..quadraticBezierTo(middle, 26, middle + half, 6),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = cord);
    for (int tag = 0; tag < tags; tag++) {
      final double x = middle + (tag - (tags - 1) / 2) * _every;
      final double off = (x - middle) / half;
      canvas
        ..save()
        ..translate(x, 16 - 10 * off * off)
        ..rotate(
            (tag.isEven ? .07 : -.05) + (1 - hung) * (tag.isEven ? .7 : -.7));
      _tag(canvas);
      canvas.restore();
    }
  }

  void _tag(Canvas canvas) {
    final Path card = Path()
      ..moveTo(-12, 12)
      ..lineTo(12, 12)
      ..lineTo(24, 26)
      ..lineTo(24, 78)
      ..lineTo(-24, 78)
      ..lineTo(-24, 26)
      ..close();
    canvas.drawLine(
        Offset.zero,
        const Offset(0, 20),
        Paint()
          ..strokeWidth = 1.4
          ..color = cord);
    if (fill case final Color fill) {
      canvas.drawPath(card, Paint()..color = fill);
      canvas.drawPath(
          card,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..color = edge);
    } else {
      LavkooTexture.broken(canvas, card, edge, stroke: 5, gap: 4);
    }
    final Paint pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..color = sign;
    canvas
      ..drawCircle(const Offset(0, 21), 2.6, pen)
      ..drawCircle(const Offset(-8, 42), 4, pen)
      ..drawCircle(const Offset(8, 60), 4, pen)
      ..drawLine(
          Offset(10 * math.cos(.7), 38), Offset(-10 * math.cos(.7), 64), pen);
  }

  @override
  bool shouldRepaint(_Tags old) =>
      old.hung != hung ||
      old.tags != tags ||
      old.fill != fill ||
      old.edge != edge;
}
