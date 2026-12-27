import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The page of the bar that was chosen: the light comes on over it, and it stays where it is.
class LitPageWidget extends StatefulWidget {
  const LitPageWidget({super.key, required this.page, required this.child});

  /// Which page [child] shows. When it is another one, the light comes on anew.
  final int page;
  final Widget child;

  @override
  State<LitPageWidget> createState() => _LitPageWidgetState();
}

class _LitPageWidgetState extends State<LitPageWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _light = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 220), value: 1);

  @override
  void didUpdateWidget(LitPageWidget old) {
    super.didUpdateWidget(old);
    if (old.page != widget.page && !LavkooMotion.isReducedByDevice(context)) {
      _light.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _light.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
      opacity: CurvedAnimation(parent: _light, curve: Curves.easeOut),
      child: widget.child);
}
