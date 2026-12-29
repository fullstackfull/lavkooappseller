import 'package:flutter/widgets.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// Lets the room of something that changes its height follow it, and gives it the room at once where the
/// phone asks for less movement.
class LavkooGrowWidget extends StatelessWidget {
  const LavkooGrowWidget(
      {super.key, this.child, this.alignment = Alignment.topCenter});

  final Widget? child;

  /// The side that stays where it is.
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => LavkooMotion.isReducedByDevice(context)
      ? child ?? const SizedBox.shrink()
      : AnimatedSize(
          duration: LavkooMotion.of(context).duration,
          curve: LavkooMotion.curve,
          alignment: alignment,
          child: child,
        );
}
