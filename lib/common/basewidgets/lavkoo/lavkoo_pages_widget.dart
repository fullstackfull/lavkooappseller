import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The pages behind a bar. Each stays as it was left. The one that is chosen comes up out of the one
/// before it while the lamp of the bar travels, and is there at once with reduced motion.
class LavkooPagesWidget extends StatefulWidget {
  const LavkooPagesWidget(
      {super.key, required this.shown, required this.pages});

  final int shown;
  final List<Widget> pages;

  @override
  State<LavkooPagesWidget> createState() => _LavkooPagesWidgetState();
}

class _LavkooPagesWidgetState extends State<LavkooPagesWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _change = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 240), value: 1)
    ..addStatusListener(_letTheOneBeforeRest);
  late final CurvedAnimation _coming =
      CurvedAnimation(parent: _change, curve: const Interval(.15, 1));
  late final CurvedAnimation _going =
      CurvedAnimation(parent: _change, curve: const Interval(0, .5));
  int? _before;

  @override
  void didUpdateWidget(LavkooPagesWidget old) {
    super.didUpdateWidget(old);
    if (old.shown == widget.shown) return;

    if (LavkooMotion.isReducedByDevice(context)) {
      _before = null;
      _change.value = 1;
    } else {
      _before = old.shown;
      _change.forward(from: 0);
    }
  }

  void _letTheOneBeforeRest(AnimationStatus status) {
    if (status.isCompleted && _before != null) setState(() => _before = null);
  }

  @override
  void dispose() {
    _coming.dispose();
    _going.dispose();
    _change.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
        children: <Widget>[
          for (final (int index, Widget page) in widget.pages.indexed)
            Offstage(
              offstage: index != widget.shown && index != _before,
              child: _Resting(
                isResting: index != widget.shown,
                child: FadeTransition(
                  opacity: index == widget.shown
                      ? _coming
                      : ReverseAnimation(_going),
                  child: page,
                ),
              ),
            ),
        ],
      );
}

/// A page that is out of sight or on its way there moves nothing, is not touched, not heard, and lets
/// go of the keyboard.
class _Resting extends StatelessWidget {
  const _Resting({required this.isResting, required this.child});

  final bool isResting;
  final Widget child;

  @override
  Widget build(BuildContext context) => TickerMode(
        enabled: !isResting,
        child: ExcludeFocus(
          excluding: isResting,
          child: ExcludeSemantics(
            excluding: isResting,
            child: IgnorePointer(ignoring: isResting, child: child),
          ),
        ),
      );
}
