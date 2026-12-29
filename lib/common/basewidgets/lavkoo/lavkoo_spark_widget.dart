import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_way.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The way a figure has gone lately, as a drawing no larger than a word. The figure beside it says how
/// much; this only says which way, so whoever hears the page hears the figure alone.
class LavkooSparkWidget extends StatelessWidget {
  const LavkooSparkWidget({
    super.key,
    required this.values,
    this.color,
    this.width = 64,
    this.height = 26,
    this.isBars = false,
  });

  /// One for every day or hour. Null is a day that has not come yet, and nothing is drawn for it. More of
  /// them than can be told apart in so small a drawing are drawn as the middle of their neighbours.
  final List<num?> values;
  final Color? color;
  final double width;
  final double height;
  final bool isBars;

  /// The least room one of them needs.
  static const double _room = 5;

  List<double?> get _apart {
    final int together = (values.length * _room / width).ceil();
    if (together <= 1) {
      return <double?>[for (final num? value in values) value?.toDouble()];
    }

    return <double?>[
      for (int first = 0; first < values.length; first += together)
        _middle(values.skip(first).take(together).nonNulls),
    ];
  }

  static double? _middle(Iterable<num> values) => values.isEmpty
      ? null
      : values.reduce((num sum, num value) => sum + value) / values.length;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final List<double?> places = _apart;
    final List<double> drawn = places.nonNulls.toList();
    if (drawn.length < 2) return const SizedBox.shrink();

    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: LavkooGrown(
          data: Object.hashAll(drawn),
          painted: (LavkooGrowth growth) => _Spark(
            values: drawn,
            places: places.length,
            color: color ?? palette.accent,
            tip: palette.accentBright,
            quiet: palette.strongBorder,
            isBars: isBars,
            isRtl: Directionality.of(context) == TextDirection.rtl,
            growth: growth,
          ),
        ),
      ),
    );
  }
}

class _Spark extends CustomPainter {
  _Spark({
    required this.values,
    required this.places,
    required this.color,
    required this.tip,
    required this.quiet,
    required this.isBars,
    required this.isRtl,
    required this.growth,
  }) : super(repaint: growth.way);

  final List<double> values;
  final int places;
  final Color color;
  final Color tip;

  /// Of a day with nothing in it.
  final Color quiet;
  final bool isBars;
  final bool isRtl;
  final LavkooGrowth growth;

  @override
  void paint(Canvas canvas, Size size) =>
      isBars ? _bars(canvas, size) : _line(canvas, size);

  double _x(Size size, double along) => isRtl ? size.width - along : along;

  void _bars(Canvas canvas, Size size) {
    final double most = math.max(values.reduce(math.max), 1e-9);
    final double room = size.width / places;
    final double width = (room * .7).clamp(2, 6);
    for (final (int index, double value) in values.indexed) {
      final double middle = _x(size, room * (index + .5));
      if (value <= 0) {
        canvas.drawCircle(
            Offset(middle, size.height - .8), .8, Paint()..color = quiet);
        continue;
      }
      final double height =
          math.max(2.5, value / most * size.height) * growth.of(index);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
            Rect.fromLTRB(middle - width / 2, size.height - height,
                middle + width / 2, size.height),
            topLeft: Radius.circular(width / 2),
            topRight: Radius.circular(width / 2)),
        Paint()
          ..color = color.withValues(alpha: .45 + .55 * index / values.length),
      );
    }
  }

  void _line(Canvas canvas, Size size) {
    final double most = values.reduce(math.max);
    final double least = values.reduce(math.min);
    final double span = math.max(most - least, 1e-9);
    final Rect room = Rect.fromLTRB(3, 5, size.width - 6, size.height - 5);
    final List<Offset> points = <Offset>[
      for (final (int index, double value) in values.indexed)
        Offset(
            _x(size, room.left + room.width * index / math.max(places - 1, 1)),
            room.bottom -
                (value - least) / span * room.height * growth.of(index)),
    ];
    final Rect box = Offset.zero & size;
    canvas.drawPath(
        lavkooWay(points),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..strokeJoin = StrokeJoin.round
          ..shader = LinearGradient(
            begin: isRtl ? Alignment.centerRight : Alignment.centerLeft,
            end: isRtl ? Alignment.centerLeft : Alignment.centerRight,
            stops: const <double>[0, .3, 1],
            colors: <Color>[
              color.withValues(alpha: .05),
              color.withValues(alpha: .75),
              color,
            ],
          ).createShader(box));
    canvas
      ..drawCircle(
          points.last, 5.5, Paint()..color = color.withValues(alpha: .22))
      ..drawCircle(points.last, 2.7, Paint()..color = tip);
  }

  @override
  bool shouldRepaint(_Spark old) =>
      old.values != values || old.color != color || old.isRtl != isRtl;
}
