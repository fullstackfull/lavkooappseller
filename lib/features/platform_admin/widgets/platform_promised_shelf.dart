import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The bottles of one product on one board, with a ribbon round each that is promised to somebody. Up to [_most] stand
/// for themselves; of more the row shows the share, and the figures beside it say how many.
class PlatformPromisedShelf extends StatelessWidget {
  const PlatformPromisedShelf(
      {super.key, required this.stock, required this.promised});

  final int stock;
  final int promised;

  static const int _most = 12;
  static const double _height = 44;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int there = math.max(0, stock);
    final int whole = math.max(there, promised);
    final double share = whole > _most ? _most / whole : 1;

    return ExcludeSemantics(
      child: SizedBox(
        height: _height,
        child: CustomPaint(
          painter: _Shelf(
            places: _most,
            there: (there * share).round(),
            promised: (promised * share).ceil(),
            isRtl: Directionality.of(context) == TextDirection.rtl,
            glass: palette.success,
            ribbon: palette.badge,
            missing: palette.error,
            board: palette.strongBorder,
          ),
        ),
      ),
    );
  }
}

class _Shelf extends CustomPainter {
  const _Shelf(
      {required this.places,
      required this.there,
      required this.promised,
      required this.isRtl,
      required this.glass,
      required this.ribbon,
      required this.missing,
      required this.board});

  final int places;
  final int there;
  final int promised;
  final bool isRtl;
  final Color glass;
  final Color ribbon;
  final Color missing;
  final Color board;

  @override
  void paint(Canvas canvas, Size size) {
    if (isRtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final double step = size.width / places;
    final double foot = size.height - 5;
    final double wide = math.min(step * .66, 19);
    for (int at = 0; at < math.min(places, math.max(there, promised)); at++) {
      final double left = step * at + (step - wide) / 2;
      final Rect body = Rect.fromLTRB(left, 14, left + wide, foot);
      final Path bottle = Path()
        ..addRRect(RRect.fromRectAndRadius(body, const Radius.circular(4)))
        ..addRRect(RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(body.center.dx, 8),
                width: wide * .46,
                height: 9),
            const Radius.circular(2)));
      final bool isThere = at < there;
      canvas.drawPath(
          bottle,
          Paint()
            ..style = isThere ? PaintingStyle.fill : PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..color = isThere
                ? glass.withValues(alpha: at < promised ? .9 : .34)
                : missing);
      if (at < promised && isThere) {
        canvas.drawRect(
            Rect.fromLTRB(body.left, body.top + 10, body.right, body.top + 15),
            Paint()..color = ribbon);
      }
    }
    canvas.drawRRect(
        RRect.fromLTRBR(
            0, foot + 1, size.width, size.height, const Radius.circular(2)),
        Paint()..color = board);
  }

  @override
  bool shouldRepaint(_Shelf old) =>
      old.there != there || old.promised != promised || old.glass != glass;
}
