import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_readable_bars.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A figure over time as the lights of a city: what came in rises from one line, what went off it hangs
/// under it, and a small level across each light says how high the same place stood before. For any
/// number of days, weeks or months.
class LavkooSkylineWidget extends StatelessWidget {
  const LavkooSkylineWidget({
    super.key,
    required this.bars,
    required this.chosen,
    required this.onChosen,
    required this.label,
    this.onLetGo,
    this.height = 176,
    this.written,
    this.under,
  });

  final List<LavkooBar> bars;
  final int chosen;
  final ValueChanged<int> onChosen;
  final String label;
  final VoidCallback? onLetGo;
  final double height;

  /// Writes an amount, for the one at the top of the scale: the largest there is to show.
  final String Function(double amount)? written;

  /// The colour of what hangs under the line. Without one it is that of what went back.
  final Color? under;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LavkooLight light = LavkooLight.of(context);
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (written != null)
          ExcludeSemantics(
            child: Text(written!(_highestOf(bars)),
                textDirection: TextDirection.ltr,
                style: LavkooType.axis.copyWith(color: palette.mutedText)),
          ),
        LavkooReadableBars(
          bars: bars,
          chosen: chosen,
          onChosen: onChosen,
          label: label,
          onLetGo: onLetGo,
          height: height,
          painted: (LavkooGrowth growth, int chosen) => _Skyline(
            bars: bars,
            chosen: chosen,
            palette: palette,
            light: light,
            isRtl: isRtl,
            growth: growth,
            under: under ?? palette.errorMark,
          ),
        ),
      ],
    );
  }
}

double _mostOf(List<LavkooBar> bars, num? Function(LavkooBar bar) of) =>
    bars.fold(
        0,
        (double most, LavkooBar bar) =>
            math.max(most, of(bar)?.toDouble() ?? 0));

/// Of what stands over the line, now and before.
double _highestOf(List<LavkooBar> bars) => math.max(
    _mostOf(bars, (LavkooBar bar) => bar.value),
    _mostOf(bars, (LavkooBar bar) => bar.before));

class _Skyline extends CustomPainter {
  _Skyline({
    required this.bars,
    required this.chosen,
    required this.palette,
    required this.light,
    required this.isRtl,
    required this.growth,
    required this.under,
  }) : super(repaint: growth.way);

  final List<LavkooBar> bars;
  final int chosen;
  final LavkooPalette palette;
  final LavkooLight light;
  final bool isRtl;
  final LavkooGrowth growth;
  final Color under;

  static const double _above = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final double rises = math.max(1e-9, _highestOf(bars));
    final double hangs = _mostOf(bars, (LavkooBar bar) => bar.wentBack);
    final double scale = (size.height - _above) / (rises + hangs);
    final double line = _above + rises * scale;
    final double room = size.width / bars.length;
    final double width = math.min(math.max(room * .52, 2), 12);

    _paintLines(canvas, size, line);
    for (final (int index, LavkooBar bar) in bars.indexed) {
      final double along = room * (index + .5);
      final double x = isRtl ? size.width - along : along;
      final double grown = growth.of(index);
      final bool isChosen = index == chosen;
      _paintLight(canvas, x, line, width, (bar.value ?? 0) * scale * grown,
          isChosen: isChosen);
      _paintBack(canvas, x, line, width, (bar.wentBack ?? 0) * scale * grown,
          isChosen: isChosen);
      _paintBefore(canvas, x, line, math.min(room - 1, width + 4),
          (bar.before ?? 0) * scale * grown);
    }
  }

  void _paintLines(Canvas canvas, Size size, double line) {
    final Paint quiet = Paint()..color = palette.border;
    canvas
      ..drawLine(const Offset(0, _above), Offset(size.width, _above), quiet)
      ..drawLine(Offset(0, (line + _above) / 2),
          Offset(size.width, (line + _above) / 2), quiet)
      ..drawLine(Offset(0, line), Offset(size.width, line),
          Paint()..color = palette.strongBorder);
  }

  void _paintLight(
      Canvas canvas, double x, double line, double width, double height,
      {required bool isChosen}) {
    if (height <= 0) return;
    final Rect box = Rect.fromLTRB(
        x - width / 2, line - math.max(height, 2), x + width / 2, line);
    final Radius top = Radius.circular(math.min(width / 2, 4));
    final RRect bar =
        RRect.fromRectAndCorners(box, topLeft: top, topRight: top);
    if (isChosen) {
      canvas.drawRRect(
          bar.inflate(3),
          Paint()
            ..color = palette.accent.withValues(alpha: .5)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
    }
    canvas.drawRRect(
        bar,
        Paint()
          ..shader = (isChosen
                  ? light.chosenBarGradient
                  : LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                          palette.accent,
                          palette.accent.withValues(alpha: .34),
                        ]))
              .createShader(box));
  }

  void _paintBack(
      Canvas canvas, double x, double line, double width, double height,
      {required bool isChosen}) {
    if (height <= 0) return;
    final Radius foot = Radius.circular(math.min(width / 2, 3));
    canvas.drawRRect(
        RRect.fromRectAndCorners(
            Rect.fromLTRB(x - width / 2, line + 1.5, x + width / 2,
                line + 1.5 + math.max(height - 1.5, 1.5)),
            bottomLeft: foot,
            bottomRight: foot),
        Paint()..color = under.withValues(alpha: isChosen ? 1 : .62));
  }

  void _paintBefore(
      Canvas canvas, double x, double line, double width, double height) {
    if (height <= 0) return;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(x, line - height),
                width: math.max(width, 3),
                height: 1.8),
            const Radius.circular(1)),
        Paint()..color = palette.text.withValues(alpha: .8));
  }

  @override
  bool shouldRepaint(_Skyline old) =>
      old.bars != bars ||
      old.chosen != chosen ||
      old.palette != palette ||
      old.isRtl != isRtl;
}
