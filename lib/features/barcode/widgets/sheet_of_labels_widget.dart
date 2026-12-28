import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The paper from the printer, small: three labels beside each other and seven under each other. The sheet that is
/// being filled lies in front, the full ones behind it.
class SheetOfLabelsWidget extends StatelessWidget {
  const SheetOfLabelsWidget({super.key, required this.labels});

  final int labels;

  static const int _across = 3;
  static const int _down = 7;

  /// As the page of the server has them.
  static const int onASheet = _across * _down;

  static int sheetsOf(int labels) => (labels / onASheet).ceil();

  /// Of a sheet from the printer, its width to its height.
  static const double _format = 210 / 297;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: AspectRatio(
          aspectRatio: _format,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: labels.toDouble()),
            duration: LavkooMotion.isReducedByDevice(context)
                ? Duration.zero
                : LavkooMotion.of(context).duration,
            curve: LavkooMotion.curve,
            builder: (_, double printed, __) => CustomPaint(
              painter: _Sheet(printed: printed, ink: LavkooPalette.light.text),
            ),
          ),
        ),
      );
}

class _Sheet extends CustomPainter {
  const _Sheet({required this.printed, required this.ink});

  final double printed;
  final Color ink;

  static const double _behind = 5;
  static const int _mostBehind = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final int full =
        math.max((printed / SheetOfLabelsWidget.onASheet).ceil() - 1, 0);
    final int behind = math.min(full, _mostBehind);
    final Size paper = Size(size.width - _behind * _mostBehind,
        size.height - _behind * _mostBehind);

    for (int sheet = behind; sheet >= 0; sheet--) {
      final Rect rect =
          Offset(sheet * _behind, (_mostBehind - sheet) * _behind) & paper;
      canvas
        ..drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(5)),
            Paint()..color = Color.lerp(Colors.white, ink, sheet * .12)!)
        ..drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(5)),
            Paint()
              ..style = PaintingStyle.stroke
              ..color = ink.withValues(alpha: .18));
      if (sheet == 0) {
        _labelsOn(canvas, rect.deflate(paper.width * .06),
            printed - full * SheetOfLabelsWidget.onASheet);
      }
    }
  }

  void _labelsOn(Canvas canvas, Rect page, double count) {
    final double width = page.width / SheetOfLabelsWidget._across;
    final double height = page.height / SheetOfLabelsWidget._down;

    for (int label = 0; label < SheetOfLabelsWidget.onASheet; label++) {
      final Rect place = Rect.fromLTWH(
              page.left + label % SheetOfLabelsWidget._across * width,
              page.top + label ~/ SheetOfLabelsWidget._across * height,
              width,
              height)
          .deflate(2.5);
      final double here = (count - label).clamp(0, 1).toDouble();
      canvas.drawRRect(
          RRect.fromRectAndRadius(place, const Radius.circular(2)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = .7
            ..color = ink.withValues(alpha: .16 + .24 * here));
      if (here > 0) _label(canvas, place.deflate(3.5), here);
    }
  }

  /// A line of words and the bars beneath it.
  void _label(Canvas canvas, Rect place, double here) {
    final Paint print = Paint()..color = ink.withValues(alpha: .82 * here);
    canvas.drawRect(
        Rect.fromLTWH(
            place.left + place.width * .2, place.top, place.width * .6, 1.6),
        Paint()..color = ink.withValues(alpha: .4 * here));
    final double top = place.top + 5;
    final math.Random bars = math.Random(7);
    double left = place.left;
    while (left < place.right - 1) {
      final double thick = .7 + bars.nextInt(3) * .7;
      canvas.drawRect(
          Rect.fromLTRB(left, top, math.min(left + thick, place.right),
              math.max(place.bottom, top)),
          print);
      left += thick + .9 + bars.nextInt(2) * .7;
    }
  }

  @override
  bool shouldRepaint(_Sheet old) => old.printed != printed || old.ink != ink;
}
