import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_texture.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Where the money of one ledger stands, as a flacon poured in layers: what can be taken out at the
/// bottom, what is held for a request hatched over it, what is still waiting on top. What has already
/// been paid is no longer in it.
class MoneyFlaconWidget extends StatelessWidget {
  const MoneyFlaconWidget(
      {super.key, required this.buckets, required this.written});

  /// Every part the ledger reports, by the name it is given, and one it did not give as null.
  final Map<String, double?> buckets;
  final String Function(double amount) written;

  static const double _width = 112;
  static const double _height = 178;

  double _part(String name) => buckets[name]?.abs() ?? 0;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final double held = math.min(_part('on_hold'), _part('available'));

    return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
      ExcludeSemantics(
        child: LavkooGrown(
          data: Object.hashAll(buckets.values),
          painted: (LavkooGrowth growth) => _FlaconPainter(
            growth: growth,
            free: _part('available') - held,
            held: held,
            waiting: _part('pending'),
            palette: palette,
          ),
          child: const SizedBox(width: _width, height: _height),
        ),
      ),
      const SizedBox(width: 20),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _layer(context, 'pending', _Mark.dotted),
            _layer(context, 'on_hold', _Mark.hatched),
            _layer(context, 'available', _Mark.full),
            const LavkooDottedLineWidget(height: 17),
            _layer(context, 'already_paid_out', null),
            _layer(context, 'total_balance', null),
          ],
        ),
      ),
    ]);
  }

  Widget _layer(BuildContext context, String name, _Mark? mark) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final double? amount = buckets[name];
    final bool isTotal = name == 'total_balance';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(spacing: 7, children: <Widget>[
          if (mark != null)
            CustomPaint(
                size: const Size.square(12),
                painter: _MarkPainter(mark: mark, palette: palette)),
          Expanded(
            child: Text(getTranslated(name, context)!,
                style: LavkooType.note.copyWith(
                    height: 1.25,
                    fontWeight: isTotal ? FontWeight.w800 : null,
                    color: isTotal ? palette.text : palette.mutedText)),
          ),
        ]),
        LavkooFigureText(
          amount == null
              ? '—'
              // Kept from left to right, or the minus of a held amount lands on its wrong side in Arabic.
              : (amount < 0
                  ? '\u2066${written(amount)}\u2069'
                  : written(amount)),
          size: isTotal ? 21 : 18,
          color: palette.text,
          markColor: palette.accent,
        ),
      ]),
    );
  }
}

enum _Mark { full, hatched, dotted }

void _fill(Canvas canvas, Rect box, _Mark mark, LavkooPalette palette) {
  switch (mark) {
    case _Mark.full:
      canvas.drawRect(
          box,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[palette.successMark, palette.successLow],
            ).createShader(box));
    case _Mark.hatched:
      canvas
        ..drawRect(box, Paint()..color = palette.accent.withValues(alpha: .22))
        ..drawRect(box, LavkooTexture.hatch(palette.accent));
    case _Mark.dotted:
      canvas.drawRect(
          box, Paint()..color = palette.successMark.withValues(alpha: .16));
      LavkooTexture.dots(canvas, box, palette.successMark);
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter({required this.mark, required this.palette});

  final _Mark mark;
  final LavkooPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipPath(Path()..addOval(Offset.zero & size));
    _fill(canvas, Offset.zero & size, mark, palette);
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.mark != mark || old.palette != palette;
}

class _FlaconPainter extends CustomPainter {
  _FlaconPainter({
    required this.growth,
    required this.free,
    required this.held,
    required this.waiting,
    required this.palette,
  }) : super(repaint: growth.way);

  final LavkooGrowth growth;
  final double free;
  final double held;
  final double waiting;
  final LavkooPalette palette;

  static const double _shoulder = 52;

  Path _glass(Size size) {
    final double middle = size.width / 2;
    final Path half = Path()
      ..moveTo(middle - 13, 30)
      ..lineTo(middle - 13, 40)
      ..cubicTo(middle - 15, 50, 2, 44, 2, _shoulder + 26)
      ..lineTo(2, size.height - 24)
      ..quadraticBezierTo(2, size.height - 2, 24, size.height - 2)
      ..lineTo(size.width - 24, size.height - 2)
      ..quadraticBezierTo(
          size.width - 2, size.height - 2, size.width - 2, size.height - 24)
      ..lineTo(size.width - 2, _shoulder + 26)
      ..cubicTo(size.width - 2, 44, middle + 15, 50, middle + 13, 40)
      ..lineTo(middle + 13, 30)
      ..close();

    return half;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Path glass = _glass(size);
    final double whole = free + held + waiting;
    canvas
      ..drawPath(glass, Paint()..color = palette.fill)
      ..save()
      ..clipPath(glass);

    if (whole > 0) {
      const double top = _shoulder + 12;
      final double room = (size.height - top) * growth.of(0);
      double foot = size.height;
      for (final (double part, _Mark mark) in <(double, _Mark)>[
        (free, _Mark.full),
        (held, _Mark.hatched),
        (waiting, _Mark.dotted),
      ]) {
        if (part <= 0) continue;
        final double high = room * part / whole;
        _fill(canvas, Rect.fromLTWH(0, foot - high, size.width, high), mark,
            palette);
        foot -= high;
        canvas.drawLine(
            Offset(0, foot),
            Offset(size.width, foot),
            Paint()
              ..strokeWidth = 1.5
              ..color = palette.text.withValues(alpha: .4));
      }
    }
    canvas
      ..restore()
      ..drawPath(
          glass,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = palette.strongBorder);

    // The stopper, and the light on the glass.
    canvas
      ..drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(
                  center: Offset(size.width / 2, 15), width: 40, height: 28),
              const Radius.circular(8)),
          Paint()
            ..shader = LinearGradient(
              colors: <Color>[palette.accentBright, palette.accent],
            ).createShader(Rect.fromLTWH(size.width / 2 - 20, 0, 40, 30)))
      ..drawLine(
          const Offset(12, _shoulder + 34),
          Offset(12, size.height - 34),
          Paint()
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round
            ..color = Colors.white.withValues(alpha: .28));
  }

  @override
  bool shouldRepaint(_FlaconPainter old) =>
      old.free != free ||
      old.held != held ||
      old.waiting != waiting ||
      old.palette != palette;
}
