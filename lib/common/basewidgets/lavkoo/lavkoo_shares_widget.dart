import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One of several things that are measured against each other.
@immutable
class LavkooShare {
  const LavkooShare({
    required this.name,
    required this.part,
    required this.figure,
    this.onTap,
  });

  final String name;

  /// How far its bar goes, from 0 to 1.
  final double part;

  /// As it is written: a count, an amount, a percentage.
  final String figure;
  final VoidCallback? onTap;
}

/// Several things measured against each other - the stars that were given, the categories that sold, the
/// countries that ordered - each a name, a figure and a bar. The order they stand in is the caller's.
class LavkooSharesWidget extends StatelessWidget {
  const LavkooSharesWidget({super.key, required this.shares, this.chosen});

  final List<LavkooShare> shares;

  /// The one that is lit, if one is meant.
  final int? chosen;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(children: <Widget>[
      for (final (int index, LavkooShare share) in shares.indexed)
        MergeSemantics(
          child: InkWell(
            onTap: share.onTap,
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  minHeight: share.onTap == null ? 0 : LavkooShape.touch),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Column(children: <Widget>[
                  Row(spacing: 12, children: <Widget>[
                    Expanded(
                      child: Text(share.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: LavkooType.note.copyWith(
                              fontWeight: FontWeight.w700,
                              color: palette.secondText)),
                    ),
                    LavkooFigureText(share.figure,
                        size: 15, weight: 450, color: palette.text),
                  ]),
                  const SizedBox(height: 7),
                  LavkooGrown(
                    data: share.part,
                    painted: (LavkooGrowth growth) => _Bar(
                      part: share.part.clamp(0, 1),
                      place: index,
                      growth: growth,
                      ground: palette.fill,
                      light: index == chosen
                          ? LavkooLight.of(context).chosenBar
                          : LavkooLight.of(context).goal,
                      isRtl: Directionality.of(context) == TextDirection.rtl,
                    ),
                    child: const SizedBox(width: double.infinity, height: 8),
                  ),
                ]),
              ),
            ),
          ),
        ),
    ]);
  }
}

class _Bar extends CustomPainter {
  _Bar({
    required this.part,
    required this.place,
    required this.growth,
    required this.ground,
    required this.light,
    required this.isRtl,
  }) : super(repaint: growth.way);

  final double part;
  final int place;
  final LavkooGrowth growth;
  final Color ground;
  final List<Color> light;
  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    final Radius round = Radius.circular(size.height / 2);
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, round),
        Paint()..color = ground);
    if (part <= 0) return;

    final double long = (size.width * part * growth.of(place * 2))
        .clamp(size.height, size.width);
    final Rect bar =
        Rect.fromLTWH(isRtl ? size.width - long : 0, 0, long, size.height);
    canvas.drawRRect(
        RRect.fromRectAndRadius(bar, round),
        Paint()
          ..shader = LinearGradient(
            begin: isRtl ? Alignment.centerRight : Alignment.centerLeft,
            end: isRtl ? Alignment.centerLeft : Alignment.centerRight,
            colors: light,
          ).createShader(bar));
  }

  @override
  bool shouldRepaint(_Bar old) =>
      old.part != part ||
      old.ground != ground ||
      old.light != light ||
      old.isRtl != isRtl;
}
