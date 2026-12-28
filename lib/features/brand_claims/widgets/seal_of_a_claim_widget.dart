import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The wax on the letter of a request: none while it is still being written, sand while the platform reads it, emerald where the right
/// was given and rose where it was not. A new one is pressed on.
class SealOfAClaimWidget extends StatelessWidget {
  const SealOfAClaimWidget({super.key, required this.status});

  /// Of the request, or nothing where none was written yet.
  final String? status;

  static const double size = 52;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final (Color? wax, IconData sign) = switch (status) {
      'submitted' || 'under_review' => (
          palette.accent,
          Icons.hourglass_top_rounded
        ),
      'approved' => (palette.successMark, Icons.check_rounded),
      'rejected' || 'revoked' => (palette.errorMark, Icons.close_rounded),
      'expired' => (palette.mutedText, Icons.history_rounded),
      'draft' => (null, Icons.edit_outlined),
      _ => (null, Icons.add_rounded),
    };
    final Color ink = wax == null
        ? palette.mutedText
        : ThemeData.estimateBrightnessForColor(wax) == Brightness.dark
            ? Colors.white
            : LavkooPalette.light.text;

    return TweenAnimationBuilder<double>(
      key: ValueKey<String?>(status),
      tween: Tween<double>(
          begin:
              wax == null || LavkooMotion.isReducedByDevice(context) ? 1 : 1.35,
          end: 1),
      duration: LavkooMotion.lightOut,
      curve: LavkooMotion.curve,
      builder: (_, double pressed, Widget? child) =>
          Transform.scale(scale: pressed, child: child),
      child: CustomPaint(
        size: const Size.square(size),
        painter: _Wax(wax: wax, line: palette.strongBorder, ink: ink),
        child: SizedBox.square(
            dimension: size, child: Icon(sign, size: 22, color: ink)),
      ),
    );
  }
}

class _Wax extends CustomPainter {
  const _Wax({required this.wax, required this.line, required this.ink});

  final Color? wax;
  final Color line;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset middle = size.center(Offset.zero);
    final double radius = size.width / 2;

    if (wax == null) {
      final Paint dots = Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;
      for (int at = 0; at < 20; at++) {
        canvas.drawArc(Rect.fromCircle(center: middle, radius: radius - 5),
            at * math.pi / 10, math.pi / 20, false, dots);
      }
      return;
    }

    // Wax runs out unevenly under the press.
    final Path blot = Path();
    for (int at = 0; at <= 72; at++) {
      final double angle = at * math.pi / 36;
      final double reach = radius *
          (.93 + .045 * math.sin(angle * 5 + .6) + .03 * math.sin(angle * 9));
      final Offset edge = middle + Offset.fromDirection(angle, reach);
      at == 0 ? blot.moveTo(edge.dx, edge.dy) : blot.lineTo(edge.dx, edge.dy);
    }
    canvas
      ..drawShadow(blot, Colors.black, 2.5, false)
      ..drawPath(blot, Paint()..color = wax!)
      ..drawCircle(
          middle,
          radius * .7,
          Paint()
            ..color = ink.withValues(alpha: .4)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2);
  }

  @override
  bool shouldRepaint(_Wax old) =>
      old.wax != wax || old.line != line || old.ink != ink;
}
