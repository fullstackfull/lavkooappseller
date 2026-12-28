import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// How the second key of a task stands.
enum PlatformSecondKey { turned, takenOut, waiting }

/// A task of a shop's team as a lock with two keys: the owner of the shop has turned his long ago, and the platform turns the
/// second or takes it out. Nothing here opens for anybody whose owner has not turned the first.
class PlatformTwoKeys extends StatelessWidget {
  const PlatformTwoKeys({super.key, required this.second, this.width = 96});

  final PlatformSecondKey second;
  final double width;

  static const double _shape = .62;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(
            begin: 0, end: second == PlatformSecondKey.turned ? 1 : 0),
        duration: LavkooMotion.of(context).duration * 2,
        curve: LavkooMotion.curve,
        builder: (_, double turned, __) => CustomPaint(
          size: Size(width, width * _shape),
          painter: _Lock(
            second: second,
            turned: turned,
            plate: LavkooLight.sandLamp,
            metal: palette.accent,
            ink: LavkooLight.onSandLamp,
            empty: palette.mutedText,
            isDark: Theme.of(context).brightness == Brightness.dark,
            isMirrored: Directionality.of(context) == TextDirection.rtl,
          ),
        ),
      ),
    );
  }
}

class _Lock extends CustomPainter {
  const _Lock({
    required this.second,
    required this.turned,
    required this.plate,
    required this.metal,
    required this.ink,
    required this.empty,
    required this.isDark,
    required this.isMirrored,
  });

  final PlatformSecondKey second;
  final double turned;
  final List<Color> plate;
  final Color metal;
  final Color ink;
  final Color empty;
  final bool isDark;

  /// The key of the owner comes first, on the side the page is read from.
  final bool isMirrored;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect body = RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(1), Radius.circular(size.height * .24));
    canvas
      ..drawRRect(
          body,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                for (final Color colour in plate)
                  colour.withValues(alpha: isDark ? .26 : .62),
              ],
            ).createShader(body.outerRect))
      ..drawRRect(
          body,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..color = metal);

    final double radius = size.height * .27;
    _hole(canvas,
        Offset(size.width * (isMirrored ? .72 : .28), size.height / 2), radius,
        key: metal, angle: 1);
    _hole(canvas,
        Offset(size.width * (isMirrored ? .28 : .72), size.height / 2), radius,
        key: second == PlatformSecondKey.takenOut ? null : metal,
        angle: turned,
        isWaiting: second == PlatformSecondKey.waiting);
  }

  /// A keyhole with the head of the [key] in it, turned by [angle] of a quarter, or with nothing in it.
  void _hole(Canvas canvas, Offset at, double radius,
      {required Color? key, required double angle, bool isWaiting = false}) {
    canvas.drawCircle(
        at,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = key ?? empty);
    if (key == null) {
      final Path slot = Path()
        ..addOval(Rect.fromCircle(
            center: at - Offset(0, radius * .2), radius: radius * .26))
        ..addRect(Rect.fromCenter(
            center: at + Offset(0, radius * .26),
            width: radius * .24,
            height: radius * .7));
      canvas.drawPath(slot, Paint()..color = empty);
      return;
    }

    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(angle * math.pi / 2);
    final RRect head = RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset.zero, width: radius * .56, height: radius * 1.5),
        Radius.circular(radius * .28));
    canvas
      ..drawRRect(
          head,
          Paint()
            ..color = key.withValues(alpha: isWaiting ? .3 : 1)
            ..style = PaintingStyle.fill)
      ..drawCircle(Offset(0, -radius * .42), radius * .12, Paint()..color = ink)
      ..restore();
  }

  @override
  bool shouldRepaint(_Lock old) =>
      old.turned != turned ||
      old.second != second ||
      old.metal != metal ||
      old.isMirrored != isMirrored;
}
