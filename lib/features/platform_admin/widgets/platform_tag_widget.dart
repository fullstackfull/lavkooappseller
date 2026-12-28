import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A tag of card on its thread, as it hangs on something that is for sale. It is lit while what it says is so.
class PlatformTagWidget extends StatelessWidget {
  const PlatformTagWidget(
      {super.key,
      required this.child,
      this.isLit = false,
      this.padding = const EdgeInsets.fromLTRB(20, 34, 20, 18)});

  final Widget child;
  final bool isLit;
  final EdgeInsets padding;

  /// How far the thread rises above the card.
  static const double _thread = 20;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LavkooLight light = LavkooLight.of(context);

    return CustomPaint(
      painter: _Card(
        paper: light.paperGradient,
        edge: isLit ? palette.accent : palette.strongBorder,
        thread: palette.accent,
        glow: isLit ? palette.badge.withValues(alpha: .28) : null,
      ),
      child: Padding(
          padding: const EdgeInsets.only(top: _thread) + padding, child: child),
    );
  }
}

class _Card extends CustomPainter {
  const _Card(
      {required this.paper,
      required this.edge,
      required this.thread,
      required this.glow});

  final Gradient paper;
  final Color edge;
  final Color thread;
  final Color? glow;

  static const double _cut = 26;
  static const double _hole = 6;

  @override
  void paint(Canvas canvas, Size size) {
    const double top = PlatformTagWidget._thread;
    final double middle = size.width / 2;
    final Offset hole = Offset(middle, top + 17);
    final Path card = Path()
      ..moveTo(_cut, top)
      ..lineTo(size.width - _cut, top)
      ..lineTo(size.width, top + _cut)
      ..lineTo(size.width, size.height - 12)
      ..quadraticBezierTo(size.width, size.height, size.width - 12, size.height)
      ..lineTo(12, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - 12)
      ..lineTo(0, top + _cut)
      ..close();
    final Path cut = Path.combine(PathOperation.difference, card,
        Path()..addOval(Rect.fromCircle(center: hole, radius: _hole)));
    if (glow case final Color glow) {
      canvas.drawPath(
          card,
          Paint()
            ..color = glow
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16));
    }
    canvas
      ..drawPath(cut, Paint()..shader = paper.createShader(Offset.zero & size))
      ..drawPath(
          cut,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = edge)
      ..drawPath(
          Path()
            ..moveTo(hole.dx, hole.dy - 1)
            ..quadraticBezierTo(middle - 16, top - 4, middle - 5, 0)
            ..moveTo(hole.dx, hole.dy - 1)
            ..quadraticBezierTo(middle + 16, top - 4, middle + 5, 0),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..strokeCap = StrokeCap.round
            ..color = thread);
  }

  @override
  bool shouldRepaint(_Card old) => old.edge != edge || old.glow != glow;
}
