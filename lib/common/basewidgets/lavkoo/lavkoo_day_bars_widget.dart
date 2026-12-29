import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_readable_bars.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Days side by side, each in a glass tube, the one that is read in the lamp. For up to a month of them;
/// more stand in a `LavkooSkylineWidget`.
class LavkooDayBarsWidget extends StatelessWidget {
  const LavkooDayBarsWidget({
    super.key,
    required this.bars,
    required this.chosen,
    required this.onChosen,
    required this.label,
    this.onLetGo,
    this.height = 138,
  });

  final List<LavkooBar> bars;
  final int chosen;
  final ValueChanged<int> onChosen;

  /// What all of the bars together show, for whoever hears the page.
  final String label;

  /// The finger has left the bars.
  final VoidCallback? onLetGo;
  final double height;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LavkooLight light = LavkooLight.of(context);
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    return LavkooReadableBars(
      bars: bars,
      chosen: chosen,
      onChosen: onChosen,
      label: label,
      onLetGo: onLetGo,
      height: height,
      painted: (LavkooGrowth growth, int chosen) => _Bars(
        bars: bars,
        chosen: chosen,
        palette: palette,
        light: light,
        isRtl: isRtl,
        growth: growth,
      ),
    );
  }
}

class _Bars extends CustomPainter {
  _Bars({
    required this.bars,
    required this.chosen,
    required this.palette,
    required this.light,
    required this.isRtl,
    required this.growth,
  }) : super(repaint: growth.way);

  final List<LavkooBar> bars;
  final int chosen;
  final LavkooPalette palette;
  final LavkooLight light;
  final bool isRtl;
  final LavkooGrowth growth;

  @override
  void paint(Canvas canvas, Size size) {
    final double most = bars.fold(
        1e-9,
        (double most, LavkooBar bar) => math.max(
            most, math.max(bar.value ?? 0, bar.before ?? 0).toDouble()));
    final double room = size.width / bars.length;
    final double width = math.min(room - math.min(5, room * .22), 30);

    for (final (int index, LavkooBar bar) in bars.indexed) {
      final double along = room * (index + .5);
      final double middle = isRtl ? size.width - along : along;
      final Rect track = Rect.fromCenter(
          center: Offset(middle, size.height / 2),
          width: width,
          height: size.height);
      _paintBar(canvas, track, bar, most,
          isChosen: index == chosen, grown: growth.of(index));
    }
  }

  void _paintBar(Canvas canvas, Rect track, LavkooBar bar, double most,
      {required bool isChosen, required double grown}) {
    final Radius round = Radius.circular(track.width / 2);
    final RRect outline = RRect.fromRectAndRadius(track, round);
    if (isChosen) {
      canvas
        ..drawRRect(
            outline.inflate(2),
            Paint()
              ..color = palette.accent.withValues(alpha: .42)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 13))
        ..drawRRect(
            outline,
            Paint()
              ..color = Color.alphaBlend(palette.accent.withValues(alpha: .2),
                  light.stage.last.withValues(alpha: 1)))
        ..drawRRect(
            outline.deflate(.75),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5
              ..color = palette.accent);
    } else {
      canvas.drawRRect(outline, Paint()..color = palette.fill);
    }

    final double inset = track.width > 16 ? 3 : 2;
    final Rect hollow = track.deflate(inset);
    final double value = (bar.value ?? 0).toDouble();
    if (value > 0) {
      final double height =
          math.max(value / most * hollow.height * grown, hollow.width * .5);
      final Rect liquid = Rect.fromLTRB(
          hollow.left, hollow.bottom - height, hollow.right, hollow.bottom);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              liquid, Radius.circular(math.min(hollow.width / 2, height / 2))),
          Paint()
            ..shader = (isChosen ? light.chosenBarGradient : light.barGradient)
                .createShader(liquid));
    }

    final num? before = bar.before;
    if (before == null || before <= 0) return;
    final double level = hollow.bottom - before / most * hollow.height * grown;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(track.center.dx, level),
                width: track.width - 2,
                height: 2),
            const Radius.circular(1)),
        Paint()..color = palette.text.withValues(alpha: .86));
  }

  @override
  bool shouldRepaint(_Bars old) =>
      old.bars != bars ||
      old.chosen != chosen ||
      old.palette != palette ||
      old.isRtl != isRtl;
}
