import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_outline.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The two linked rings of the house, and a light that runs round them while the app waits for an
/// answer. With reduced motion the rings stand still, half lit.
class LavkooRingsWidget extends StatefulWidget {
  const LavkooRingsWidget({super.key, this.width = 72, this.label});

  final double width;

  /// What is being waited for, for whoever hears the page.
  final String? label;

  @override
  State<LavkooRingsWidget> createState() => _LavkooRingsWidgetState();
}

class _LavkooRingsWidgetState extends State<LavkooRingsWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _round =
      AnimationController(vsync: this, duration: const Duration(seconds: 1));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (LavkooMotion.isReducedByDevice(context)) {
      _round.stop();
    } else if (!_round.isAnimating) {
      _round.repeat();
    }
  }

  @override
  void dispose() {
    _round.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      label: widget.label,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size(widget.width, widget.width / 2),
          painter: _Rings(
              round: _round, base: palette.strongBorder, light: palette.accent),
        ),
      ),
    );
  }
}

class _Rings extends CustomPainter {
  _Rings({required this.round, required this.base, required this.light})
      : super(repaint: round);

  final Animation<double> round;
  final Color base;
  final Color light;

  static final Path _way = lavkooOutline(
      'M48 24C42 13 34 6 24 6a18 18 0 1 0 0 36c10 0 18-7 24-18c6-11 14-18 24-18a18 18 0 1 1 0 36C62 42 54 35 48 24Z');
  static const double _lit = .22;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 96, size.height / 48);
    Paint line(double width, Color color) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width
      ..color = color;
    canvas.drawPath(_way, line(3, base));

    final metric = _way.computeMetrics().first;
    final double from = metric.length * round.value;
    final double to = from + metric.length * _lit;
    final Paint lamp = line(3.5, light);
    canvas.drawPath(metric.extractPath(from, to), lamp);
    if (to > metric.length) {
      canvas.drawPath(metric.extractPath(0, to - metric.length), lamp);
    }
  }

  @override
  bool shouldRepaint(_Rings old) => old.base != base || old.light != light;
}
