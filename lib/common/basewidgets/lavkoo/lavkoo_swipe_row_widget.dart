import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_swipe_hint_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// What a row does when it is pushed aside.
@immutable
class LavkooSwipeAct {
  const LavkooSwipeAct({
    required this.icon,
    required this.label,
    required this.onDone,
    this.isForward = true,
  });

  final IconData icon;
  final String label;

  /// Called once the finger lets go beyond the threshold. What moves money or stock asks first, in a
  /// sheet.
  final VoidCallback onDone;

  /// One step on (green), or something beside the way, such as a call (sand).
  final bool isForward;
}

/// A row that is pushed aside with the thumb. The light under it fills like a liquid; past the threshold
/// it is solid and the hand feels it, and letting go does what is written there. Whatever a swipe does
/// can be done without one: the page has a button for it, and a screen reader finds it by name.
class LavkooSwipeRowWidget extends StatefulWidget {
  const LavkooSwipeRowWidget({
    super.key,
    required this.child,
    this.towardsEnd,
    this.towardsStart,
    this.corner = LavkooShape.stage,
    this.list,
  });

  final Widget child;
  final LavkooSwipeAct? towardsEnd;
  final LavkooSwipeAct? towardsStart;
  final double corner;

  /// The list the row belongs to, if a [LavkooSwipeHintWidget] over it explains the two ways.
  final String? list;

  static const double threshold = 104;

  @override
  State<LavkooSwipeRowWidget> createState() => _LavkooSwipeRowWidgetState();
}

class _LavkooSwipeRowWidgetState extends State<LavkooSwipeRowWidget>
    with SingleTickerProviderStateMixin {
  static const double _heavy = .45;

  /// How far the row lies aside: more than nothing towards the end of the line, less towards its start.
  late final AnimationController _aside =
      AnimationController.unbounded(vsync: this);
  double _finger = 0;
  bool _isPast = false;

  double get _towardsEnd =>
      Directionality.of(context) == TextDirection.rtl ? -1 : 1;

  LavkooSwipeAct? _actAt(double aside) =>
      aside > 0 ? widget.towardsEnd : (aside < 0 ? widget.towardsStart : null);

  @override
  void dispose() {
    _aside.dispose();
    super.dispose();
  }

  /// A row that is caught on its way back goes on from where it lies.
  void _catch(DragStartDetails _) {
    final double lies = _aside.value;
    final double beyond = lies.abs() - LavkooSwipeRowWidget.threshold;
    _aside.stop();
    _finger = beyond <= 0
        ? lies
        : (LavkooSwipeRowWidget.threshold + beyond / _heavy) * lies.sign;
  }

  void _push(DragUpdateDetails finger) {
    _finger += finger.primaryDelta! * _towardsEnd;
    final double way = _finger.abs();
    const double limit = LavkooSwipeRowWidget.threshold;
    final double held = way <= limit ? way : limit + (way - limit) * _heavy;
    _aside.value = _actAt(_finger) == null ? 0 : held * _finger.sign;

    final bool isPast = _aside.value.abs() >= limit;
    if (isPast && !_isPast) LavkooHaptics.threshold();
    _isPast = isPast;
  }

  void _letGo([DragEndDetails? _]) {
    final LavkooSwipeAct? act = _isPast ? _actAt(_aside.value) : null;
    if (act != null && widget.list != null) {
      LavkooSwipesLearnt.add(widget.list!, isTowardsEnd: _aside.value > 0);
    }
    _finger = 0;
    _isPast = false;
    if (LavkooMotion.isReducedByDevice(context)) {
      _aside.value = 0;
    } else {
      _aside.follow(0, LavkooMotion.tight);
    }
    act?.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final bool isMovable =
        widget.towardsEnd != null || widget.towardsStart != null;

    return Semantics(
      customSemanticsActions: <CustomSemanticsAction, VoidCallback>{
        for (final LavkooSwipeAct act in <LavkooSwipeAct?>[
          widget.towardsEnd,
          widget.towardsStart,
        ].nonNulls)
          CustomSemanticsAction(label: act.label): act.onDone,
      },
      child: GestureDetector(
        excludeFromSemantics: true,
        onHorizontalDragStart: isMovable ? _catch : null,
        onHorizontalDragUpdate: isMovable ? _push : null,
        onHorizontalDragEnd: isMovable ? _letGo : null,
        onHorizontalDragCancel: isMovable ? _letGo : null,
        child: AnimatedBuilder(
          animation: _aside,
          builder: (BuildContext context, Widget? row) {
            final LavkooSwipeAct? act = _actAt(_aside.value);
            return Stack(children: <Widget>[
              if (act != null)
                Positioned.fill(
                  child: _Under(
                    act: act,
                    aside: _aside.value.abs(),
                    isAtStart: _aside.value > 0,
                    corner: widget.corner,
                  ),
                ),
              Transform.translate(
                  offset: Offset(_aside.value * _towardsEnd, 0), child: row),
            ]);
          },
          child: widget.child,
        ),
      ),
    );
  }
}

/// The light that is uncovered, and the word in it.
class _Under extends StatelessWidget {
  const _Under({
    required this.act,
    required this.aside,
    required this.isAtStart,
    required this.corner,
  });

  final LavkooSwipeAct act;
  final double aside;
  final bool isAtStart;
  final double corner;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final double filled =
        (aside / LavkooSwipeRowWidget.threshold).clamp(0, 1).toDouble();
    final bool isPast = filled >= 1;
    final (Color soft, Color full, Color quiet, Color loud) = act.isForward
        ? (
            palette.successSoft,
            palette.successMark,
            palette.success,
            palette.background
          )
        : (
            palette.warningSoft,
            palette.badge,
            palette.warning,
            palette.onBadge
          );
    final Color words = isPast ? loud : quiet;

    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
            color: isPast ? full : soft,
            borderRadius: BorderRadius.circular(corner)),
        child: Align(
          alignment: isAtStart
              ? AlignmentDirectional.centerStart
              : AlignmentDirectional.centerEnd,
          child: SizedBox(
            width: aside,
            child: OverflowBox(
              minWidth: 0,
              maxWidth: LavkooSwipeRowWidget.threshold,
              child: Opacity(
                opacity: filled,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Transform.scale(
                        scale: isPast ? 1.12 : .8 + .2 * filled,
                        child: Icon(act.icon, size: 24, color: words)),
                    const SizedBox(height: 3),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(act.label,
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: LavkooType.small
                              .copyWith(height: 1.2, color: words)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
