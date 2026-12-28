import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_spoken.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// One of several choices in a row that is pushed with the finger: the state of a list, a kind of goods.
/// The chosen one is always brought into sight.
class LavkooChoicesWidget<T> extends StatefulWidget {
  const LavkooChoicesWidget({
    super.key,
    required this.choices,
    required this.chosen,
    required this.onChosen,
    this.counts = const <Never, int>{},
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
    this.clipBehavior = Clip.hardEdge,
  });

  /// Each choice and the words it is offered with.
  final Map<T, String> choices;
  final T? chosen;
  final ValueChanged<T> onChosen;

  /// How many things wait behind a choice, where that is known.
  final Map<T, int> counts;
  final EdgeInsetsGeometry padding;

  /// [Clip.none] for a row inside the margins of a page, which then runs out to the edges of the screen.
  final Clip clipBehavior;

  @override
  State<LavkooChoicesWidget<T>> createState() => _LavkooChoicesWidgetState<T>();
}

class _LavkooChoicesWidgetState<T> extends State<LavkooChoicesWidget<T>> {
  final GlobalKey _chosen = GlobalKey();

  @override
  void initState() {
    super.initState();
    _bringIntoSight(isAtOnce: true);
  }

  @override
  void didUpdateWidget(LavkooChoicesWidget<T> old) {
    super.didUpdateWidget(old);
    if (old.chosen != widget.chosen) {
      _bringIntoSight();
    } else if (old.choices.length != widget.choices.length) {
      _bringIntoSight(isAtOnce: true);
    }
  }

  void _bringIntoSight({bool isAtOnce = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? chip = _chosen.currentContext;
      if (!mounted || chip == null) return;
      final ScrollableState? row = Scrollable.maybeOf(chip);
      final RenderObject? box = chip.findRenderObject();
      if (row == null || box == null) return;
      // Only this row moves: `Scrollable.ensureVisible` would push the page along with it.
      row.position.ensureVisible(box,
          alignment: .5,
          duration:
              isAtOnce ? Duration.zero : LavkooMotion.of(context).duration,
          curve: LavkooMotion.travel);
    });
  }

  void _choose(T choice) {
    if (choice != widget.chosen) LavkooHaptics.selection();
    widget.onChosen(choice);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: widget.padding,
      clipBehavior: widget.clipBehavior,
      child: Row(spacing: 7, children: <Widget>[
        for (final MapEntry<T, String> choice in widget.choices.entries)
          _Choice(
            key: choice.key == widget.chosen ? _chosen : null,
            label: choice.value,
            count: widget.counts[choice.key],
            isChosen: choice.key == widget.chosen,
            onTap: () => _choose(choice.key),
          ),
      ]),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    super.key,
    required this.label,
    required this.count,
    required this.isChosen,
    required this.onTap,
  });

  final String label;
  final int? count;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isCounted = count != null;

    return Semantics(
      selected: isChosen,
      button: true,
      label: lavkooSpoken(<String?>[label, if (isCounted) '$count']),
      excludeSemantics: true,
      onTap: onTap,
      child: AnimatedContainer(
        duration: LavkooMotion.of(context).duration,
        curve: LavkooMotion.curve,
        constraints: const BoxConstraints(minHeight: 44),
        decoration: BoxDecoration(
          color: isChosen ? palette.text : palette.fill,
          borderRadius: BorderRadius.circular(LavkooShape.button),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            customBorder: const StadiumBorder(),
            highlightColor: Colors.transparent,
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                  start: 17, end: isCounted ? 6 : 17, top: 6, bottom: 6),
              child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
                Text(label,
                    style: LavkooType.words(14.5, FontWeight.w700,
                        isChosen ? palette.surface : palette.secondText)),
                if (isCounted) ...<Widget>[
                  const SizedBox(width: 9),
                  _Count(count: count!, isChosen: isChosen),
                ],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.count, required this.isChosen});

  final int count;
  final bool isChosen;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Container(
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
          color: isChosen ? palette.badge : palette.strongFill,
          borderRadius: BorderRadius.circular(16)),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text('$count',
            textDirection: TextDirection.ltr,
            style: LavkooType.figure(13.5,
                weight: 600, color: isChosen ? palette.onBadge : palette.text)),
      ),
    );
  }
}
