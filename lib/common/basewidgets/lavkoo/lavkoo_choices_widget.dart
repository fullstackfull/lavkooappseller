import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_chip_widget.dart';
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

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: widget.padding,
      clipBehavior: widget.clipBehavior,
      child: Row(spacing: 7, children: <Widget>[
        for (final MapEntry<T, String> choice in widget.choices.entries)
          LavkooChipWidget(
            key: choice.key == widget.chosen ? _chosen : null,
            label: choice.value,
            count: widget.counts[choice.key],
            isChosen: choice.key == widget.chosen,
            onTap: () => widget.onChosen(choice.key),
          ),
      ]),
    );
  }
}
