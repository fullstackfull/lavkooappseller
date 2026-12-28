import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The time between two days as a thread: what is gone of it is drawn through, and a bead lies on today.
/// What has not begun has its bead at the beginning, what is over ends at a wall.
class LavkooLifeWidget extends StatelessWidget {
  const LavkooLifeWidget({
    super.key,
    required this.from,
    required this.to,
    this.isQuiet = false,
    this.written,
  });

  final DateTime? from;
  final DateTime? to;

  /// Whether it does not count now, such as a coupon that is switched off: its thread then does not shine.
  final bool isQuiet;

  /// The two days in words; day, month and year where nothing is said.
  final String? written;

  static double _gone(DateTime from, DateTime to) {
    final int whole = DayNames.daysBetween(from, to) + 1;
    final int until = DayNames.daysBetween(from, DateTime.now());

    return whole <= 0 ? 1 : (until / whole).clamp(0, 1).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final DateTime? from = this.from;
    final DateTime? to = this.to;
    if (from == null || to == null) return const SizedBox.shrink();

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            height: 14,
            child: CustomPaint(
              painter: _Thread(
                gone: _gone(from, to),
                isRtl: Directionality.of(context) == TextDirection.rtl,
                isOver: DateUtils.dateOnly(to)
                    .isBefore(DateUtils.dateOnly(DateTime.now())),
                way: palette.strongBorder,
                colour: isQuiet ? palette.mutedText : palette.accent,
                ground: palette.surface,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(written ?? DayNames.range(context, from, to),
              style: LavkooType.note
                  .copyWith(fontSize: 13, color: palette.mutedText)),
        ]);
  }
}

class _Thread extends CustomPainter {
  const _Thread({
    required this.gone,
    required this.isRtl,
    required this.isOver,
    required this.way,
    required this.colour,
    required this.ground,
  });

  final double gone;
  final bool isRtl;
  final bool isOver;
  final Color way;
  final Color colour;
  final Color ground;

  static const double _bead = 5;

  @override
  void paint(Canvas canvas, Size size) {
    final double y = size.height / 2;
    Offset at(double part) {
      final double x = _bead + (size.width - 2 * _bead) * part;
      return Offset(isRtl ? size.width - x : x, y);
    }

    final Paint line = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = way;
    for (double part = gone; part < 1; part += 6 / size.width) {
      canvas.drawCircle(at(part), 1.1, Paint()..color = way);
    }
    canvas.drawLine(
        at(0),
        at(gone),
        line
          ..color = colour
          ..strokeWidth = 3);
    if (isOver) {
      canvas.drawLine(
          at(1) - const Offset(0, 5), at(1) + const Offset(0, 5), line);
      return;
    }
    canvas
      ..drawCircle(at(gone), _bead, Paint()..color = ground)
      ..drawCircle(
          at(gone),
          _bead - 1,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..color = colour);
  }

  @override
  bool shouldRepaint(_Thread old) =>
      old.gone != gone ||
      old.isRtl != isRtl ||
      old.isOver != isOver ||
      old.colour != colour ||
      old.way != way;
}
