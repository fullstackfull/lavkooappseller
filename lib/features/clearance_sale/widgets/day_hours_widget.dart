import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The hours of a day from midnight to midnight, those in which the sale is open drawn in light.
class DayHoursWidget extends StatelessWidget {
  const DayHoursWidget({super.key, required this.from, required this.to});

  /// As the server writes them, such as "09:00 AM". Without them the sale is open all day.
  final String? from;
  final String? to;

  static final DateFormat _hours = DateFormat('hh:mm a', 'en_US');

  /// An hour of the server as a moment of some day.
  static DateTime? read(String? hour) =>
      hour == null ? null : _hours.tryParse(hour);

  /// A moment as the server takes its hour.
  static String write(DateTime moment) => _hours.format(moment);

  static double? _partOfTheDay(String? hour) {
    final DateTime? moment = read(hour);

    return moment == null
        ? null
        : (moment.hour * 60 + moment.minute) / (24 * 60);
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return SizedBox(
      height: 22,
      width: double.infinity,
      child: CustomPaint(
        painter: _Hours(
            from: _partOfTheDay(from) ?? 0,
            to: _partOfTheDay(to) ?? 1,
            isRtl: Directionality.of(context) == TextDirection.rtl,
            open: palette.accent,
            shut: palette.strongBorder),
      ),
    );
  }
}

class _Hours extends CustomPainter {
  const _Hours(
      {required this.from,
      required this.to,
      required this.isRtl,
      required this.open,
      required this.shut});

  final double from;
  final double to;
  final bool isRtl;
  final Color open;
  final Color shut;

  static const int _halfHours = 48;

  @override
  void paint(Canvas canvas, Size size) {
    final double step = size.width / _halfHours;
    final double thick = math.min(3, step * .5);
    for (int at = 0; at < _halfHours; at++) {
      final double part = (at + .5) / _halfHours;
      final bool isOpen = part >= from && part <= to;
      final double x = (at + .5) * step;
      final double height = isOpen ? size.height : size.height * .38;
      canvas.drawLine(
          Offset(isRtl ? size.width - x : x, (size.height - height) / 2),
          Offset(isRtl ? size.width - x : x, (size.height + height) / 2),
          Paint()
            ..strokeWidth = thick
            ..strokeCap = StrokeCap.round
            ..color = isOpen ? open : shut);
    }
  }

  @override
  bool shouldRepaint(_Hours old) =>
      old.from != from ||
      old.to != to ||
      old.isRtl != isRtl ||
      old.open != open ||
      old.shut != shut;
}
