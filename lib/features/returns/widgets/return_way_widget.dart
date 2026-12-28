import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/returns/enums/return_stand_enum.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The way back in small: four stops from the customer's door to the shelf, joined as far as the goods
/// have come and dotted from there on. The word for it stands beside it.
class ReturnWayWidget extends StatelessWidget {
  const ReturnWayWidget({super.key, required this.stand});

  final ReturnStand stand;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(
          size: const Size(double.infinity, 16),
          painter: _Way(
            at: ReturnStand.way.indexOf(stand),
            palette: LavkooPalette.of(context),
            direction: Directionality.of(context),
          ),
        ),
      );
}

class _Way extends CustomPainter {
  const _Way(
      {required this.at, required this.palette, required this.direction});

  /// The last stop that was reached.
  final int at;
  final LavkooPalette palette;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (direction == TextDirection.rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    const double here = 6;
    final double y = size.height / 2;
    final int gaps = ReturnStand.way.length - 1;
    final double step = (size.width - 2 * here) / gaps;
    Offset stop(int index) => Offset(here + step * index, y);
    final Paint line = Paint()
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    for (int gap = 0; gap < gaps; gap++) {
      final Offset from = stop(gap);
      final Offset to = stop(gap + 1);
      if (gap < at) {
        canvas.drawLine(from, to, line..color = palette.accent);
      } else {
        for (double x = from.dx + here + 4; x < to.dx - here; x += 6) {
          canvas.drawCircle(
              Offset(x, y), .9, Paint()..color = palette.strongBorder);
        }
      }
    }
    for (int index = 0; index <= gaps; index++) {
      final bool isHere = index == at;
      if (isHere) {
        canvas.drawCircle(stop(index), here + 2,
            Paint()..color = palette.accent.withValues(alpha: .22));
      }
      canvas.drawCircle(stop(index), isHere ? 4.6 : 3,
          Paint()..color = index <= at ? palette.accent : palette.strongBorder);
    }
  }

  @override
  bool shouldRepaint(_Way old) =>
      old.at != at || old.palette != palette || old.direction != direction;
}
