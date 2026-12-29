import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How a bead is filled: what is well is full, what is still on its way is half full, what came to nothing
/// is struck out.
enum BeadFill { full, half, struck }

/// What a bead is: a pearl for an order, a flacon for a product.
enum BeadShape { pearl, flacon }

/// One kind among the beads.
class CountedBeads {
  const CountedBeads(
      {required this.fill, required this.count, required this.name});

  final BeadFill fill;
  final int count;
  final String name;
}

/// Things that can be counted, drawn as what they are: one bead for each, so that their kinds are seen as a
/// number of orders or of products and not as a part of a bar. Where there are too many to draw, a bead
/// stands for several and it is said for how many.
class CountedBeadsWidget extends StatelessWidget {
  const CountedBeadsWidget(
      {super.key, required this.kinds, this.shape = BeadShape.pearl});

  final List<CountedBeads> kinds;
  final BeadShape shape;

  static const int _most = 110;
  static const double _step = 17;

  int get _total =>
      kinds.fold(0, (int total, CountedBeads kind) => total + kind.count);

  /// How many of them a bead stands for: 1, 2, 5, 10, 20, 50 and so on.
  static int worthOf(int total) {
    int worth = 1;
    for (int round = 0; total / worth > _most; round++) {
      worth = round % 3 == 1 ? worth ~/ 2 * 5 : worth * 2;
    }
    return worth;
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int worth = worthOf(_total);
    final List<BeadFill> beads = <BeadFill>[
      for (final CountedBeads kind in kinds)
        for (int bead = 0; bead < (kind.count / worth).ceil(); bead++)
          kind.fill,
    ];

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (beads.isNotEmpty)
            ExcludeSemantics(child: _string(context, beads)),
          if (worth > 1)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                  '${getTranslated('each_mark_stands_for', context)} $worth',
                  style: LavkooType.note.copyWith(color: palette.mutedText)),
            ),
          const SizedBox(height: 16),
          Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: <Widget>[
                for (final CountedBeads kind in kinds)
                  Expanded(child: _count(context, kind)),
              ]),
        ]);
  }

  Widget _string(BuildContext context, List<BeadFill> beads) {
    return LayoutBuilder(builder: (BuildContext context, BoxConstraints box) {
      final int inARow = math.max(1, box.maxWidth ~/ _step);

      return SizedBox(
        height: (beads.length / inARow).ceil() * _step,
        child: LavkooGrown(
          data: Object.hashAll(beads),
          painted: (LavkooGrowth growth) => _BeadsPainter(
            beads: beads,
            shape: shape,
            inARow: inARow,
            palette: LavkooPalette.of(context),
            growth: growth,
            isRtl: Directionality.of(context) == TextDirection.rtl,
          ),
        ),
      );
    });
  }

  Widget _count(BuildContext context, CountedBeads kind) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return MergeSemantics(
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            LavkooFigureText(kind.count.grouped, size: 26, color: palette.text),
            const SizedBox(height: 2),
            Row(spacing: 7, children: <Widget>[
              SizedBox.square(
                dimension: 13,
                child: CustomPaint(
                    painter: _BeadPainter(
                        fill: kind.fill, shape: shape, palette: palette)),
              ),
              Flexible(
                  child: Text(kind.name,
                      style:
                          LavkooType.note.copyWith(color: palette.secondText))),
            ]),
          ]),
    );
  }
}

/// Draws one bead of [radius] round [middle].
void _drawBead(Canvas canvas, Offset middle, double radius, BeadFill fill,
    BeadShape shape, LavkooPalette palette) {
  final Color colour = switch (fill) {
    BeadFill.full => palette.successMark,
    BeadFill.half => palette.accent,
    BeadFill.struck => palette.errorMark,
  };
  final Paint solid = Paint()..color = colour;
  final Paint line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5
    ..strokeCap = StrokeCap.round
    ..color = colour;
  final Rect body = shape == BeadShape.pearl
      ? Rect.fromCircle(center: middle, radius: radius)
      : Rect.fromLTRB(middle.dx - radius * .78, middle.dy - radius * .35,
          middle.dx + radius * .78, middle.dy + radius);
  final RRect vessel = RRect.fromRectAndRadius(
      body, Radius.circular(shape == BeadShape.pearl ? radius : radius * .4));

  if (shape == BeadShape.flacon) {
    canvas.drawRRect(
        RRect.fromLTRBR(
            middle.dx - radius * .32,
            middle.dy - radius,
            middle.dx + radius * .32,
            middle.dy - radius * .5,
            const Radius.circular(1)),
        solid);
  }
  switch (fill) {
    case BeadFill.full:
      canvas.drawRRect(vessel, solid);
    case BeadFill.half:
      canvas
        ..save()
        ..clipRRect(vessel)
        ..drawRect(
            Rect.fromLTRB(body.left, body.center.dy, body.right, body.bottom),
            solid)
        ..restore()
        ..drawRRect(vessel.deflate(.75), line);
    case BeadFill.struck:
      final double arm = radius * .42;
      canvas
        ..drawRRect(vessel.deflate(.75), line)
        ..drawLine(body.center.translate(-arm, -arm),
            body.center.translate(arm, arm), line);
  }
}

class _BeadPainter extends CustomPainter {
  const _BeadPainter(
      {required this.fill, required this.shape, required this.palette});

  final BeadFill fill;
  final BeadShape shape;
  final LavkooPalette palette;

  @override
  void paint(Canvas canvas, Size size) => _drawBead(
      canvas, size.center(Offset.zero), size.width / 2, fill, shape, palette);

  @override
  bool shouldRepaint(_BeadPainter old) =>
      old.fill != fill || old.shape != shape || old.palette != palette;
}

class _BeadsPainter extends CustomPainter {
  _BeadsPainter({
    required this.beads,
    required this.shape,
    required this.inARow,
    required this.palette,
    required this.growth,
    required this.isRtl,
  }) : super(repaint: growth.way);

  final List<BeadFill> beads;
  final BeadShape shape;
  final int inARow;
  final LavkooPalette palette;
  final LavkooGrowth growth;
  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    const double step = CountedBeadsWidget._step;
    for (final (int place, BeadFill fill) in beads.indexed) {
      final double grown = growth.of(place * 22 ~/ beads.length);
      if (grown <= 0) continue;
      final double along = (place % inARow + .5) * step;
      _drawBead(
          canvas,
          Offset(isRtl ? size.width - along : along,
              (place ~/ inARow + .5) * step),
          5.8 * grown,
          fill,
          shape,
          palette);
    }
  }

  @override
  bool shouldRepaint(_BeadsPainter old) =>
      old.beads != beads ||
      old.inARow != inARow ||
      old.palette != palette ||
      old.isRtl != isRtl;
}
