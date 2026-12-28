import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

/// How things move here: light comes quickly and goes slowly, what is held in the hand follows it on a
/// tight spring, what rises from below comes on a soft one. A phone that asks for reduced motion gets
/// everything at once and misses nothing.
@immutable
class LavkooMotion {
  const LavkooMotion._({required this.duration, required this.stagger});

  static const LavkooMotion elegant = LavkooMotion._(
      duration: Duration(milliseconds: 280),
      stagger: Duration(milliseconds: 22));

  static const LavkooMotion reduced =
      LavkooMotion._(duration: Duration.zero, stagger: Duration.zero);

  static const Duration lightIn = Duration(milliseconds: 160);
  static const Duration lightOut = Duration(milliseconds: 420);

  /// A pane whose figure has changed brightens and fades.
  static const Duration flash = Duration(milliseconds: 900);

  /// A band of light crosses what was asked for anew.
  static const Duration sweep = Duration(milliseconds: 760);

  /// Bars and liquids grow from their line, one a little after the other.
  static const Duration grow = Duration(milliseconds: 620);

  /// A figure rolls to the one that replaces it.
  static const Duration roll = Duration(milliseconds: 560);

  /// The same under a finger that is still moving.
  static const Duration quickRoll = Duration(milliseconds: 170);

  /// How long a message stays, and how long one with a way back.
  static const Duration toast = Duration(milliseconds: 2600);
  static const Duration undo = Duration(milliseconds: 6000);

  static const Curve curve = Cubic(.22, 1, .36, 1);
  static const Curve travel = Cubic(.2, .8, .2, 1);
  static const Curve open = Cubic(.4, .05, .3, 1);

  static const SpringDescription tight =
      SpringDescription(mass: 1, stiffness: 420, damping: 36);
  static const SpringDescription soft =
      SpringDescription(mass: 1, stiffness: 220, damping: 28);

  /// A spring that comes to its goal as fast as it can without passing it, so that a value can be
  /// given a new goal on the way. [quickness] is 7 for a figure, 16 for one under a finger, 26 for a
  /// handle.
  static SpringDescription following(double quickness) => SpringDescription(
      mass: 1, stiffness: quickness * quickness, damping: 2 * quickness);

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
  final Duration stagger;

  /// When the [index]th of a row of things starts. The wait stops growing after the sixth, so the end
  /// of a long list never lags behind the finger.
  Duration startOf(int index) => stagger * index.clamp(0, 6);
}

extension LavkooFollowing on AnimationController {
  /// Sends the value to [goal] from wherever it is and however fast it is going there now.
  TickerFuture follow(double goal, SpringDescription spring) {
    final double speed = isAnimating ? velocity : 0;

    return animateWith(SpringSimulation(spring, value, goal, speed,
        tolerance: const Tolerance(distance: .002, velocity: .02),
        snapToEnd: true));
  }
}
