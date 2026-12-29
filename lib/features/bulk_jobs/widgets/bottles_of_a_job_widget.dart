import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_texture.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/domain/models/bulk_job_models.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The products of a change as small bottles: a full one was changed, a broken outline was not, a pale one still waits. A change of more
/// products than there is room for is drawn in proportion, and what was not changed is never too few to be seen.
class BottlesOfAJobWidget extends StatelessWidget {
  const BottlesOfAJobWidget({super.key, required this.job, this.rows = 2});

  final BulkJobModel job;

  /// As many rows as it may take.
  final int rows;

  static const Size bottle = Size(11, 23);
  static const double _gap = 5;

  @override
  Widget build(BuildContext context) {
    if (job.total < 1) return const SizedBox.shrink();
    final LavkooPalette palette = LavkooPalette.of(context);

    return ExcludeSemantics(
      child: LayoutBuilder(builder: (BuildContext context, BoxConstraints box) {
        final int inARow =
            math.max(1, (box.maxWidth + _gap) ~/ (bottle.width + _gap));
        final int drawn = math.min(job.total, inARow * rows);
        final int refused = _share(job.failed, of: drawn);
        final int changed =
            math.min(drawn - refused, _share(job.succeeded, of: drawn));

        return SizedBox(
          width: double.infinity,
          height: (drawn / inARow).ceil() * (bottle.height + _gap) - _gap,
          child: LavkooGrown(
            data: (drawn, changed, refused),
            painted: (LavkooGrowth growth) => _Tray(
              growth: growth,
              direction: Directionality.of(context),
              inARow: inARow,
              signs: <BottleSign>[
                for (int at = 0; at < drawn; at++)
                  at < changed
                      ? BottleSign.changed
                      : at < changed + refused
                          ? BottleSign.refused
                          : BottleSign.waiting,
              ],
              palette: palette,
            ),
          ),
        );
      }),
    );
  }

  int _share(int part, {required int of}) =>
      part < 1 ? 0 : math.max(1, (part * of / job.total).round());
}

/// What became of one product, as it is drawn in the tray and beside its word.
enum BottleSign { changed, refused, waiting }

/// One such bottle for the line that says what it means.
class BottleSignWidget extends StatelessWidget {
  const BottleSignWidget(this.sign, {super.key});

  final BottleSign sign;

  @override
  Widget build(BuildContext context) => CustomPaint(
      size: BottlesOfAJobWidget.bottle,
      painter: _OneBottle(sign: sign, palette: LavkooPalette.of(context)));
}

void _draw(Canvas canvas, Rect place, BottleSign sign, LavkooPalette palette) {
  final double width = place.width;
  final Rect cap = Rect.fromLTWH(
      place.left + width * .3, place.top, width * .4, place.height * .17);
  final Rect body = Rect.fromLTRB(
      place.left, place.top + place.height * .25, place.right, place.bottom);
  final Path glass = Path()
    ..addRRect(RRect.fromRectAndRadius(cap, const Radius.circular(1.2)))
    ..addRRect(RRect.fromRectAndCorners(body,
        topLeft: Radius.circular(width * .42),
        topRight: Radius.circular(width * .42),
        bottomLeft: const Radius.circular(2.5),
        bottomRight: const Radius.circular(2.5)));

  switch (sign) {
    case BottleSign.changed:
      canvas.drawPath(glass, Paint()..color = palette.successMark);
    case BottleSign.waiting:
      canvas.drawPath(glass, Paint()..color = palette.strongFill);
    case BottleSign.refused:
      LavkooTexture.broken(canvas, glass, palette.errorMark, stroke: 3, gap: 2);
  }
}

class _OneBottle extends CustomPainter {
  const _OneBottle({required this.sign, required this.palette});

  final BottleSign sign;
  final LavkooPalette palette;

  @override
  void paint(Canvas canvas, Size size) =>
      _draw(canvas, (Offset.zero & size).deflate(.75), sign, palette);

  @override
  bool shouldRepaint(_OneBottle old) =>
      old.sign != sign || old.palette != palette;
}

class _Tray extends CustomPainter {
  _Tray({
    required this.growth,
    required this.direction,
    required this.inARow,
    required this.signs,
    required this.palette,
  }) : super(repaint: growth.way);

  final LavkooGrowth growth;
  final TextDirection direction;
  final int inARow;
  final List<BottleSign> signs;
  final LavkooPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    const Size bottle = BottlesOfAJobWidget.bottle;
    const double gap = BottlesOfAJobWidget._gap;

    for (final (int at, BottleSign sign) in signs.indexed) {
      final double from = at % inARow * (bottle.width + gap);
      final double left = direction == TextDirection.rtl
          ? size.width - from - bottle.width
          : from;
      final double top = at ~/ inARow * (bottle.height + gap);
      final double grown = growth.of(at);
      if (grown <= 0) continue;
      final Rect place = (Offset(left, top) & bottle).deflate(.75);
      _draw(
          canvas,
          Rect.fromLTRB(
              place.left,
              place.bottom - place.height * (.3 + .7 * grown),
              place.right,
              place.bottom),
          sign,
          palette);
    }
  }

  @override
  bool shouldRepaint(_Tray old) =>
      old.signs != signs || old.palette != palette || old.inARow != inARow;
}
