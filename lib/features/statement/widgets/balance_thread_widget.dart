import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/statement/domain/models/statement_models.dart';

/// Where the balance of each currency stood at every line of the statement, between the least and the
/// most it was in these lines, so that it can be drawn as a thread down the margin of the paper.
class BalanceThreads {
  BalanceThreads(List<StatementEntryModel> entries) {
    for (final (int line, StatementEntryModel entry) in entries.indexed) {
      _linesOf.putIfAbsent(
              entry.currencyCode ?? '', () => <int, double>{})[line] =
          entry.balanceAfter;
    }
    for (final Map<int, double> lines in _linesOf.values) {
      final double least = lines.values.reduce(math.min);
      final double range = lines.values.reduce(math.max) - least;
      lines.updateAll((_, double balance) =>
          range == 0 ? .5 : .12 + .88 * (balance - least) / range);
    }
  }

  final Map<String, Map<int, double>> _linesOf = <String, Map<int, double>>{};

  List<String> get currencies => _linesOf.keys.toList();

  /// The place of the thread of [currency] at [line], also on a line that belongs to another currency;
  /// none above its first line and below its last.
  double? placeAt(String currency, int line) {
    final Map<int, double> lines = _linesOf[currency]!;
    if (lines[line] case final double place) return place;

    final int? above = lines.keys.where((int l) => l < line).lastOrNull;
    final int? below = lines.keys.where((int l) => l > line).firstOrNull;
    if (above == null || below == null) return null;

    return lines[above]! +
        (lines[below]! - lines[above]!) * (line - above) / (below - above);
  }
}

/// The piece of the threads that runs beside one line: from the middle between it and the line above to
/// the middle between it and the line below, with a bead where the balance changed.
class BalanceThreadPainter extends CustomPainter {
  const BalanceThreadPainter({
    required this.threads,
    required this.line,
    required this.currency,
    required this.colours,
    required this.rest,
    required this.isLeftToRight,
  });

  final BalanceThreads threads;
  final int line;

  /// Whose balance this line changed.
  final String currency;
  final List<Color> colours;
  final Color rest;
  final bool isLeftToRight;

  static const double _bead = 4.5;

  @override
  void paint(Canvas canvas, Size size) {
    double x(double place) {
      final double from = _bead + 1 + place * (size.width - 2 * _bead - 2);

      return isLeftToRight ? from : size.width - from;
    }

    // The rule between the margin and what is written.
    canvas.drawLine(
        Offset(isLeftToRight ? size.width + 6 : -6, 0),
        Offset(isLeftToRight ? size.width + 6 : -6, size.height),
        Paint()
          ..color = rest
          ..strokeWidth = 1);

    for (final (int index, String code) in threads.currencies.indexed) {
      final double? here = threads.placeAt(code, line);
      if (here == null) continue;
      final Color colour = colours[index % colours.length];
      final double middle = size.height / 2;
      final double? above = threads.placeAt(code, line - 1);
      final double? below = threads.placeAt(code, line + 1);
      final Path thread = Path();
      if (above == null) {
        thread.moveTo(x(here), middle);
      } else {
        final double from = x((above + here) / 2);
        thread
          ..moveTo(from, 0)
          ..quadraticBezierTo(x(here), middle * .5, x(here), middle);
      }
      if (below != null) {
        thread.quadraticBezierTo(
            x(here), middle * 1.5, x((here + below) / 2), size.height);
      }
      canvas.drawPath(
          thread,
          Paint()
            ..color = colour
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = 2);
      if (code == currency) {
        canvas.drawCircle(
            Offset(x(here), middle), _bead, Paint()..color = colour);
      }
    }
  }

  @override
  bool shouldRepaint(BalanceThreadPainter old) =>
      old.threads != threads ||
      old.line != line ||
      old.rest != rest ||
      old.isLeftToRight != isLeftToRight;
}
