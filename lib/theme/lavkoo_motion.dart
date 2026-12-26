import 'package:flutter/material.dart';

/// How long a thing moves, how far and along which curve: the "elegant" level of LAVKOO Signature
/// Glass. A phone that asks for reduced motion gets a short fade and nothing that travels.
@immutable
class LavkooMotion {
  const LavkooMotion._(
      {required this.duration, required this.distance, required this.stagger});

  static const LavkooMotion elegant = LavkooMotion._(
      duration: Duration(milliseconds: 420),
      distance: 24,
      stagger: Duration(milliseconds: 60));

  static const LavkooMotion reduced = LavkooMotion._(
      duration: Duration(milliseconds: 120),
      distance: 0,
      stagger: Duration.zero);

  static const Curve curve = Cubic(.22, 1, .36, 1);

  static LavkooMotion of(BuildContext context) =>
      isReducedByDevice(context) ? reduced : elegant;

  static bool isReducedByDevice(BuildContext context) {
    final MediaQueryData? media = MediaQuery.maybeOf(context);
    return media != null &&
        (media.disableAnimations ||
            media.accessibleNavigation ||
            // iOS answers "Reduce Motion" here and leaves the flag above alone.
            (View.maybeOf(context)
                    ?.platformDispatcher
                    .accessibilityFeatures
                    .reduceMotion ??
                false));
  }

  final Duration duration;

  /// How far a thing may travel, in pixels. 0 leaves fading only.
  final double distance;
  final Duration stagger;

  /// When the [index]th of a row of things starts. The wait stops growing after the sixth, so the end
  /// of a long list never lags behind the finger.
  Duration startOf(int index) => stagger * index.clamp(0, 6);
}

/// A page rises a little and appears; the one it covers stays where it is.
class LavkooPageTransitionsBuilder extends PageTransitionsBuilder {
  const LavkooPageTransitionsBuilder();

  @override
  Duration get transitionDuration => LavkooMotion.elegant.duration;

  @override
  Duration get reverseTransitionDuration => transitionDuration * .6;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final Animation<double> eased = CurvedAnimation(
        parent: animation,
        curve: LavkooMotion.curve,
        reverseCurve: LavkooMotion.curve.flipped);
    final double distance = LavkooMotion.of(context).distance;

    return FadeTransition(
      opacity: eased,
      child: distance == 0
          ? child
          : AnimatedBuilder(
              animation: eased,
              builder: (BuildContext context, Widget? child) =>
                  Transform.translate(
                      offset: Offset(0, distance * (1 - eased.value)),
                      child: child),
              child: child,
            ),
    );
  }
}
