import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// When people order: a small arch for every hour of every weekday, the fuller the brighter. A touch
/// reads one of them, and [tell] says it in words under the drawing.
class LavkooHeatWidget extends StatefulWidget {
  const LavkooHeatWidget({
    super.key,
    required this.hours,
    required this.days,
    required this.tell,
    this.firstHour = 0,
    this.lastHour = 23,
  });

  /// Seven weekdays, each with its twenty-four hours.
  final List<List<int>> hours;

  /// The names of the seven days, short, in the same order.
  final List<String> days;

  /// An hour in words: "Wednesday at 11, 14 orders".
  final String Function(int day, int hour, int orders) tell;

  /// The hours that are drawn. Night hours without an order need no room.
  final int firstHour;
  final int lastHour;

  @override
  State<LavkooHeatWidget> createState() => _LavkooHeatWidgetState();
}

class _LavkooHeatWidgetState extends State<LavkooHeatWidget> {
  static const double _names = 62;
  static const double _row = 21;

  (int, int)? _touched;

  /// The fullest hour, which is told until another one is touched.
  (int, int) get _fullest {
    (int, int) fullest = (0, widget.firstHour);
    for (int day = 0; day < widget.hours.length; day++) {
      for (int hour = 0; hour < widget.hours[day].length; hour++) {
        if (widget.hours[day][hour] > widget.hours[fullest.$1][fullest.$2]) {
          fullest = (day, hour);
        }
      }
    }
    return fullest;
  }

  void _read(Offset finger, double width, bool isRtl) {
    final int columns = widget.lastHour - widget.firstHour + 1;
    final double along = (isRtl ? width - finger.dx : finger.dx) - _names;
    final int column =
        (along / ((width - _names) / columns)).floor().clamp(0, columns - 1);
    final int day =
        (finger.dy / _row).floor().clamp(0, widget.hours.length - 1);
    final (int, int) place = (day, widget.firstHour + column);
    if (place == _touched) return;
    LavkooHaptics.selection();
    setState(() => _touched = place);
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    final (int day, int hour) = _touched ?? _fullest;
    final String told = widget.tell(day, hour, widget.hours[day][hour]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(told, style: LavkooType.label.copyWith(color: palette.text)),
        const SizedBox(height: 10),
        ExcludeSemantics(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints room) =>
                GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (TapDownDetails finger) =>
                  _read(finger.localPosition, room.maxWidth, isRtl),
              onHorizontalDragUpdate: (DragUpdateDetails finger) =>
                  _read(finger.localPosition, room.maxWidth, isRtl),
              child: SizedBox(
                width: room.maxWidth,
                height: _row * widget.hours.length + 20,
                child: LavkooGrown(
                  data: Object.hashAll(widget.hours.expand((List<int> d) => d)),
                  painted: (LavkooGrowth growth) => _Heat(
                    hours: widget.hours,
                    days: widget.days,
                    firstHour: widget.firstHour,
                    lastHour: widget.lastHour,
                    chosen: (day, hour),
                    palette: palette,
                    isRtl: isRtl,
                    growth: growth,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Heat extends CustomPainter {
  _Heat({
    required this.hours,
    required this.days,
    required this.firstHour,
    required this.lastHour,
    required this.chosen,
    required this.palette,
    required this.isRtl,
    required this.growth,
  }) : super(repaint: growth.way);

  final List<List<int>> hours;
  final List<String> days;
  final int firstHour;
  final int lastHour;
  final (int, int) chosen;
  final LavkooPalette palette;
  final bool isRtl;
  final LavkooGrowth growth;

  @override
  void paint(Canvas canvas, Size size) {
    const double names = _LavkooHeatWidgetState._names;
    const double row = _LavkooHeatWidgetState._row;
    final int columns = lastHour - firstHour + 1;
    final double column = (size.width - names) / columns;
    final int most = hours.fold(
        0, (int most, List<int> day) => math.max(most, day.reduce(math.max)));

    for (final (int day, List<int> ofTheDay) in hours.indexed) {
      _word(canvas, size, days[day], 0, day * row + row / 2, isAtTheEdge: true);
      for (int hour = firstHour; hour <= lastHour; hour++) {
        final double along = names + (hour - firstHour + .5) * column;
        final Rect arch = Rect.fromCenter(
            center:
                Offset(isRtl ? size.width - along : along, day * row + row / 2),
            width: math.min(column - 2, 15),
            height: 15);
        final double shown = growth.of(hour - firstHour);
        final Color light = palette.heat[_step(ofTheDay[hour], most)];
        final RRect shape = RRect.fromRectAndCorners(arch,
            topLeft: Radius.circular(arch.width / 2),
            topRight: Radius.circular(arch.width / 2),
            bottomLeft: const Radius.circular(3),
            bottomRight: const Radius.circular(3));
        canvas.drawRRect(
            shape, Paint()..color = light.withValues(alpha: light.a * shown));
        if ((day, hour) == chosen) {
          canvas.drawRRect(
              shape.inflate(1.6),
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.6
                ..color = palette.accent);
        }
      }
    }
    for (int hour = firstHour; hour <= lastHour; hour += 4) {
      _word(canvas, size, '$hour', names + (hour - firstHour + .5) * column,
          hours.length * row + 11);
    }
  }

  static int _step(int orders, int most) =>
      orders == 0 || most == 0 ? 0 : (orders / most * 5).ceil().clamp(1, 5);

  void _word(Canvas canvas, Size size, String word, double along, double y,
      {bool isAtTheEdge = false}) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
          text: word,
          style: isAtTheEdge
              ? LavkooType.small.copyWith(
                  fontWeight: FontWeight.w500, color: palette.secondText)
              : LavkooType.figure(11, weight: 500, color: palette.mutedText)),
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
    )..layout();
    final double x = isAtTheEdge
        ? (isRtl ? size.width - painter.width : 0)
        : (isRtl ? size.width - along : along) - painter.width / 2;
    painter
      ..paint(canvas, Offset(x, y - painter.height / 2))
      ..dispose();
  }

  @override
  bool shouldRepaint(_Heat old) =>
      old.hours != hours ||
      old.chosen != chosen ||
      old.palette != palette ||
      old.isRtl != isRtl;
}
