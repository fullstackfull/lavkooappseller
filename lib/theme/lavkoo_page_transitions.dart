import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_ground.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// Where on the screen the next page opens from: the card that was touched, or the place of the touch.
abstract final class LavkooOpening {
  static Rect? _from;
  static final Expando<Rect> _ofPage = Expando<Rect>();

  /// The finger went down at [place], and nobody has said yet what lies there.
  static void touchedAt(Offset place) =>
      _from = Rect.fromCenter(center: place, width: 132, height: 64);

  /// What was touched is the box of [context].
  static void touched(BuildContext context) {
    final RenderObject? box = context.findRenderObject();
    if (box is RenderBox && box.attached && box.hasSize) {
      _from = box.localToGlobal(Offset.zero) & box.size;
    }
  }

  static Rect? _of(PageRoute<Object?> page) {
    final Rect? from = _ofPage[page] ?? _from;
    if (from != null) _ofPage[page] = from;
    return from;
  }
}

/// A page grows out of what was touched and goes back into it. It carries the ground of the app with it
/// while it moves, so that the page below never shows through.
class LavkooPageTransitionsBuilder extends PageTransitionsBuilder {
  const LavkooPageTransitionsBuilder();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 440);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 300);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (LavkooMotion.isReducedByDevice(context)) return child;

    final Rect? from = LavkooOpening._of(route);
    final LavkooLight light = LavkooLight.of(context);
    final TextDirection direction = Directionality.of(context);

    return AnimatedBuilder(
      animation: animation,
      builder: (BuildContext context, Widget? child) {
        final bool isMoving = animation.value < 1;
        final double open = LavkooMotion.open.transform(animation.value);

        return Opacity(
          opacity: isMoving
              ? (.3 + open * 2.4).clamp(0, 1) * _shown(animation.value)
              : 1,
          child: ClipPath(
            clipBehavior: isMoving && from != null ? Clip.antiAlias : Clip.none,
            clipper: from == null ? null : _Opening(from: from, open: open),
            child: CustomPaint(
              painter: isMoving
                  ? LavkooGroundPainter(light: light, direction: direction)
                  : null,
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }

  /// Nothing of the page is left at the very start, where only the card is.
  static double _shown(double value) => (value * 6).clamp(0, 1);
}

class _Opening extends CustomClipper<Path> {
  const _Opening({required this.from, required this.open});

  final Rect from;
  final double open;

  @override
  Path getClip(Size size) {
    final RRect card =
        RRect.fromRectAndRadius(from, Radius.circular(from.shortestSide / 3));
    final RRect page =
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(28));

    return Path()..addRRect(RRect.lerp(card, page, open)!);
  }

  @override
  bool shouldReclip(_Opening old) => old.open != open || old.from != from;
}
