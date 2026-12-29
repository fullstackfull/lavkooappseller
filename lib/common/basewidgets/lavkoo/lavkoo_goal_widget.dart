import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_texture.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How much of a whole is there: what is in the hand is solid, the rest is hatched.
class LavkooGoalWidget extends StatelessWidget {
  const LavkooGoalWidget({
    super.key,
    required this.part,
    required this.spoken,
    this.height = 20,
  });

  /// From 0 to 1. More than the whole is drawn as the whole.
  final double part;

  /// What the bar says, in words.
  final String spoken;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: spoken,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: LavkooGrown(
          data: part,
          painted: (LavkooGrowth growth) => _Goal(
            part: part.clamp(0, 1),
            palette: LavkooPalette.of(context),
            light: LavkooLight.of(context),
            isRtl: Directionality.of(context) == TextDirection.rtl,
            growth: growth,
          ),
        ),
      ),
    );
  }
}

class _Goal extends CustomPainter {
  _Goal({
    required this.part,
    required this.palette,
    required this.light,
    required this.isRtl,
    required this.growth,
  }) : super(repaint: growth.way);

  final double part;
  final LavkooPalette palette;
  final LavkooLight light;
  final bool isRtl;
  final LavkooGrowth growth;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect box = Offset.zero & size;
    final RRect track =
        RRect.fromRectAndRadius(box, Radius.circular(size.height / 2));
    canvas
      ..drawRRect(track, Paint()..color = palette.strongFill)
      ..drawRRect(track, LavkooTexture.hatch(palette.strongBorder));

    if (part <= 0) return;
    final Rect hollow = box.deflate(3);
    final double width =
        (hollow.width * part * growth.of(0)).clamp(hollow.height, hollow.width);
    final Rect filled = isRtl
        ? Rect.fromLTRB(
            hollow.right - width, hollow.top, hollow.right, hollow.bottom)
        : Rect.fromLTRB(
            hollow.left, hollow.top, hollow.left + width, hollow.bottom);
    canvas.drawRRect(
        RRect.fromRectAndRadius(filled, Radius.circular(hollow.height / 2)),
        Paint()
          ..shader = LinearGradient(
            begin: isRtl ? Alignment.centerRight : Alignment.centerLeft,
            end: isRtl ? Alignment.centerLeft : Alignment.centerRight,
            colors: light.goal,
          ).createShader(filled));
  }

  @override
  bool shouldRepaint(_Goal old) =>
      old.part != part || old.palette != palette || old.isRtl != isRtl;
}
