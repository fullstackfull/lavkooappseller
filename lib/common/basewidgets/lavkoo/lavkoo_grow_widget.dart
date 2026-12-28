import 'package:flutter/widgets.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// Lets the room of something that changes its height follow it, and gives it the room at once where the
/// phone asks for less movement.
class LavkooGrowWidget extends StatelessWidget {
  const LavkooGrowWidget({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) => LavkooMotion.isReducedByDevice(context)
      ? child ?? const SizedBox.shrink()
      : AnimatedSize(
          duration: LavkooMotion.of(context).duration,
          curve: LavkooMotion.curve,
          alignment: Alignment.topCenter,
          child: child,
        );
}
