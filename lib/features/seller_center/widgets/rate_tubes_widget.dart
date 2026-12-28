import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A rate that has to stay under a line.
class LimitedRate {
  const LimitedRate({
    required this.name,
    required this.rate,
    required this.written,
    required this.color,
    required this.isOver,
    this.ceiling,
    this.ceilingWritten,
  });

  final String name;
  final double rate;
  final String written;
  final Color color;

  /// As the marketplace judges it, not as this drawing would.
  final bool isOver;

  /// The limit the marketplace has published; null where it has published none.
  final double? ceiling;
  final String? ceilingWritten;
}

/// The rates that may not rise too high, each in a glass of the bench. The mark is the limit, at one height
/// for all of them; what stands over it has crossed its line.
class RateTubesWidget extends StatelessWidget {
  const RateTubesWidget({super.key, required this.rates});

  final List<LimitedRate> rates;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: <Widget>[
          for (final LimitedRate rate in rates)
            Expanded(
              child: MergeSemantics(
                child: Column(children: <Widget>[
                  LavkooGrown(
                    data: rate.rate,
                    painted: (LavkooGrowth growth) =>
                        _Tube(rate: rate, palette: palette, growth: growth),
                    child: const SizedBox(height: 176, width: 74),
                  ),
                  const SizedBox(height: 10),
                  LavkooFigureText(rate.written, size: 24, color: rate.color),
                  Text(getTranslated(rate.name, context)!,
                      textAlign: TextAlign.center,
                      style: LavkooType.note.copyWith(
                          color: palette.text, fontWeight: FontWeight.w700)),
                  if (rate.ceilingWritten != null)
                    Text(
                        '${getTranslated('ceiling_is', context)} ${lavkooApart(rate.ceilingWritten!)}',
                        textAlign: TextAlign.center,
                        style:
                            LavkooType.note.copyWith(color: palette.mutedText)),
                ]),
              ),
            ),
        ]);
  }
}

class _Tube extends CustomPainter {
  _Tube({required this.rate, required this.palette, required this.growth})
      : super(repaint: growth.way);

  final LimitedRate rate;
  final LavkooPalette palette;
  final LavkooGrowth growth;

  /// The limit stands here in every glass, so that three limits are one line to the eye.
  static const double _line = .62;

  /// What the line stands for in a glass whose limit nobody has published.
  static const double _usual = .2;

  double get _level {
    final double ceiling = (rate.ceiling ?? 0) > 0 ? rate.ceiling! : _usual;

    return (rate.rate / ceiling * _line).clamp(0, .94) * growth.of(2);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Rect glass =
        Rect.fromLTRB(size.width * .2, 14, size.width * .8, size.height - 2);
    final RRect body = RRect.fromRectAndCorners(glass,
        bottomLeft: Radius.circular(glass.width / 2),
        bottomRight: Radius.circular(glass.width / 2));

    canvas
      ..drawRRect(body, Paint()..color = palette.fill)
      ..save()
      ..clipRRect(body.deflate(3));
    final double top = glass.bottom - glass.height * _level;
    canvas.drawRect(
        Rect.fromLTRB(glass.left, top, glass.right, glass.bottom),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              rate.color.withValues(alpha: .72),
              rate.color,
            ],
          ).createShader(glass));
    if (_level > 0) {
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(glass.center.dx, top),
              width: glass.width - 6,
              height: 7),
          Paint()..color = Color.lerp(rate.color, Colors.white, .42)!);
    }
    canvas.restore();

    _drawGlass(canvas, glass, body);
    _drawMeasure(canvas, glass);
    if ((rate.ceiling ?? 0) > 0) _drawLimit(canvas, size, glass);
  }

  void _drawMeasure(Canvas canvas, Rect glass) {
    final Paint mark = Paint()
      ..strokeWidth = 1.2
      ..color = palette.strongBorder;
    for (int step = 1; step <= 5; step++) {
      final double y = glass.bottom - glass.height * _line * step / 4;
      canvas.drawLine(Offset(glass.right - (step.isEven ? 13 : 8), y),
          Offset(glass.right - 2, y), mark);
    }
  }

  void _drawGlass(Canvas canvas, Rect glass, RRect body) {
    final Paint edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = palette.strongBorder;
    canvas
      ..drawRRect(body, edge)
      ..drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTRB(glass.left - 5, glass.top - 6, glass.right + 5,
                  glass.top + 1),
              const Radius.circular(4)),
          Paint()..color = palette.strongBorder)
      ..drawLine(
          Offset(glass.left + 9, glass.top + 14),
          Offset(glass.left + 9, glass.bottom - 34),
          Paint()
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round
            ..color = Colors.white.withValues(alpha: .24));
  }

  void _drawLimit(Canvas canvas, Size size, Rect glass) {
    final double y = glass.bottom - glass.height * _line;
    final Paint line = Paint()
      ..strokeWidth = 1.6
      ..color = rate.isOver ? palette.errorMark : palette.text;
    for (double x = 0; x < size.width; x += 7) {
      canvas.drawLine(Offset(x, y), Offset(x + 4, y), line);
    }
  }

  @override
  bool shouldRepaint(_Tube old) => old.rate != rate || old.palette != palette;
}
