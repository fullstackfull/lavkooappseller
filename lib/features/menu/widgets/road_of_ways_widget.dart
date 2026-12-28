import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/features/menu/domain/way_of_the_app.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Ways that have to do with orders, as the stops of the road an order takes from the shop to its customer and back.
class RoadOfWaysWidget extends StatelessWidget {
  const RoadOfWaysWidget({super.key, required this.ways});

  final List<WayOfTheApp> ways;

  static const double _mark = 54;

  /// The least room a stop needs for its name.
  static const double _stop = 58;

  @override
  Widget build(BuildContext context) {
    final double grown = MediaQuery.textScalerOf(context).scale(1);

    return LayoutBuilder(builder: (BuildContext context, BoxConstraints room) {
      final int onARoad = math.min(
          ways.length, math.max(2, (room.maxWidth / (_stop * grown)).floor()));
      final double width = room.maxWidth / onARoad;

      return Column(spacing: 18, children: <Widget>[
        for (int first = 0; first < ways.length; first += onARoad)
          Stack(children: <Widget>[
            PositionedDirectional(
              top: _mark / 2,
              start: 0,
              end: 0,
              child: CustomPaint(
                size: const Size.fromHeight(2),
                painter: _Road(LavkooPalette.of(context).accent),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (final WayOfTheApp way in ways.skip(first).take(onARoad))
                  SizedBox(width: width, child: _way(context, way)),
              ],
            ),
          ]),
      ]);
    });
  }

  Widget _way(BuildContext context, WayOfTheApp way) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPressWidget(
      onTap: way.onTap,
      child: Column(children: <Widget>[
        Container(
          width: _mark,
          height: _mark,
          decoration: BoxDecoration(
            color: palette.primary,
            shape: BoxShape.circle,
            border: Border.all(color: palette.background, width: 4),
          ),
          child: Icon(way.icon, size: 23, color: palette.onPrimary),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text(way.word,
              textAlign: TextAlign.center,
              style: LavkooType.words(13.5, FontWeight.w500, palette.text)
                  .copyWith(height: 1.3)),
        ),
      ]),
    );
  }
}

/// The dotted middle line of a road.
class _Road extends CustomPainter {
  const _Road(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint dash = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (double x = 2; x < size.width - 6; x += 13) {
      canvas.drawLine(Offset(x, 1), Offset(x + 6, 1), dash);
    }
  }

  @override
  bool shouldRepaint(_Road old) => old.color != color;
}
