import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/security/domain/models/security_models.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How the line to another system stands: what it was last sent arrived, it does not answer, it rests, or
/// nothing has been sent to it yet.
enum LineToASystem {
  arrives,
  breaks,
  rests,
  unused;

  static LineToASystem of(WebhookModel system) {
    if (system.isDisabled || system.consecutiveFailures > 0) return breaks;
    if (!system.isActive) return rests;
    return system.neverCalled ? unused : arrives;
  }
}

/// The line from the shop to a system it tells what happens: whole while what is sent arrives, broken where
/// it does not.
class LineToASystemWidget extends StatelessWidget {
  const LineToASystemWidget({super.key, required this.line});

  final LineToASystem line;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isLit = line == LineToASystem.arrives;

    return ExcludeSemantics(
      child: Row(children: <Widget>[
        _End(icon: Icons.storefront_outlined, palette: palette),
        Expanded(
          child: SizedBox(
            height: 38,
            child: CustomPaint(
              painter: _Wire(
                line: line,
                isRtl: Directionality.of(context) == TextDirection.rtl,
                color: switch (line) {
                  LineToASystem.arrives => palette.accent,
                  LineToASystem.breaks => palette.errorMark,
                  _ => palette.mutedText,
                },
              ),
            ),
          ),
        ),
        _End(icon: Icons.webhook_rounded, palette: palette, isLit: isLit),
      ]),
    );
  }
}

class _End extends StatelessWidget {
  const _End({required this.icon, required this.palette, this.isLit = false});

  final IconData icon;
  final LavkooPalette palette;
  final bool isLit;

  @override
  Widget build(BuildContext context) => Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isLit ? null : palette.fill,
          gradient: isLit ? LavkooLight.lampOf(LavkooLight.sandLamp) : null,
          border: isLit ? null : Border.all(color: palette.strongBorder),
        ),
        child: Icon(icon,
            size: 19, color: isLit ? LavkooLight.onSandLamp : palette.text),
      );
}

class _Wire extends CustomPainter {
  const _Wire({required this.line, required this.color, required this.isRtl});

  final LineToASystem line;
  final Color color;
  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (isRtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final double middle = size.height / 2;
    final double end = size.width;
    final Paint pen = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    switch (line) {
      case LineToASystem.arrives:
        canvas.drawLine(Offset(0, middle), Offset(end, middle), pen);
      case LineToASystem.breaks:
        final double broken = end * .62;
        canvas
          ..drawLine(Offset(0, middle), Offset(broken - 14, middle), pen)
          ..drawLine(Offset(broken + 14, middle), Offset(end, middle),
              pen..color = color.withValues(alpha: .34));
        pen.color = color;
        for (final double way in <double>[-1, 1]) {
          canvas.drawLine(Offset(broken - 5, middle - 5 * way),
              Offset(broken + 5, middle + 5 * way), pen);
        }
      case LineToASystem.rests:
      case LineToASystem.unused:
        for (double at = 5; at < end; at += 9) {
          canvas.drawCircle(Offset(at, middle), 1.4, pen);
        }
        if (line == LineToASystem.rests) {
          for (final double beside in <double>[-3.5, 3.5]) {
            canvas.drawLine(Offset(end / 2 + beside, middle - 7),
                Offset(end / 2 + beside, middle + 7), pen..strokeWidth = 3);
          }
        }
    }
  }

  @override
  bool shouldRepaint(_Wire old) =>
      old.line != line || old.color != color || old.isRtl != isRtl;
}
