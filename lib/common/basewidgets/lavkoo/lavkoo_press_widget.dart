import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_page_transitions.dart';

/// What is pressed and is neither a button nor a pane, such as a photograph: it gives way a little under
/// the finger, is felt in the hand, and tells the next page where it opens from.
class LavkooPressWidget extends StatefulWidget {
  const LavkooPressWidget({
    super.key,
    required this.child,
    required this.onTap,
    this.label,
  });

  final Widget child;
  final VoidCallback? onTap;

  /// What it does, where the child does not say so itself.
  final String? label;

  @override
  State<LavkooPressWidget> createState() => _LavkooPressWidgetState();
}

class _LavkooPressWidgetState extends State<LavkooPressWidget> {
  bool _isDown = false;

  void _hold(bool isDown) {
    if (widget.onTap != null) setState(() => _isDown = isDown);
  }

  void _press() {
    LavkooHaptics.light();
    LavkooOpening.touched(context);
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final bool isReduced = LavkooMotion.isReducedByDevice(context);

    return Semantics(
      button: widget.onTap != null,
      label: widget.label,
      excludeSemantics: widget.label != null,
      onTap: widget.onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: widget.onTap == null ? null : _press,
        onTapDown: (_) => _hold(true),
        onTapUp: (_) => _hold(false),
        onTapCancel: () => _hold(false),
        child: AnimatedScale(
          scale: _isDown && !isReduced ? .97 : 1,
          duration: _isDown ? LavkooMotion.lightIn : LavkooMotion.lightOut,
          curve: LavkooMotion.curve,
          child: widget.child,
        ),
      ),
    );
  }
}
