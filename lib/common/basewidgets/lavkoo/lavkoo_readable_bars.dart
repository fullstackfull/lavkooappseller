import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One bar: a day, an hour, a month.
@immutable
class LavkooBar {
  const LavkooBar({
    required this.value,
    required this.spoken,
    this.name,
    this.before,
    this.wentBack,
  });

  /// How high it stands beside the others. Null is one that has not come yet: its place is there, and
  /// nothing stands in it.
  final num? value;

  /// The same place in the period before, drawn as a small level across the bar.
  final num? before;

  /// What was cancelled or came back, for a drawing that has a line to hang it from.
  final num? wentBack;

  /// What is heard for it: the day and its figure as it is written.
  final String spoken;

  /// The word under it. Not every bar needs one.
  final String? name;

  @override
  bool operator ==(Object other) =>
      other is LavkooBar &&
      other.value == value &&
      other.before == before &&
      other.wentBack == wentBack &&
      other.name == name;

  @override
  int get hashCode => Object.hash(value, before, wentBack, name);
}

/// What every row of bars has in common: a finger that is laid on them or drawn over them reads any of
/// them and feels each one, a screen reader walks through them, and their names stand under them. How
/// they look is the matter of whoever [painted] them.
class LavkooReadableBars extends StatefulWidget {
  const LavkooReadableBars({
    super.key,
    required this.bars,
    required this.chosen,
    required this.onChosen,
    required this.label,
    required this.onLetGo,
    required this.height,
    required this.painted,
  });

  final List<LavkooBar> bars;
  final int chosen;
  final ValueChanged<int> onChosen;

  /// What all of the bars together show, for whoever hears the page.
  final String label;

  /// The finger has left the bars.
  final VoidCallback? onLetGo;
  final double height;
  final CustomPainter Function(LavkooGrowth growth, int chosen) painted;

  @override
  State<LavkooReadableBars> createState() => _LavkooReadableBarsState();
}

class _LavkooReadableBarsState extends State<LavkooReadableBars> {
  int get _last =>
      widget.bars.lastIndexWhere((LavkooBar bar) => bar.value != null);

  void _choose(int index) {
    final int kept = index.clamp(0, math.max(_last, 0));
    if (kept == widget.chosen) return;
    LavkooHaptics.selection();
    widget.onChosen(kept);
  }

  void _read(Offset finger, double width, bool isRtl) {
    final double along = isRtl ? width - finger.dx : finger.dx;
    _choose((along / width * widget.bars.length).floor());
  }

  @override
  Widget build(BuildContext context) {
    if (widget.bars.isEmpty) return const SizedBox.shrink();
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    final int chosen = widget.chosen.clamp(0, widget.bars.length - 1);

    return Column(children: <Widget>[
      Semantics(
        container: true,
        slider: true,
        label: widget.label,
        value: widget.bars[chosen].spoken,
        increasedValue: chosen < _last ? widget.bars[chosen + 1].spoken : null,
        decreasedValue: chosen > 0 ? widget.bars[chosen - 1].spoken : null,
        onIncrease: chosen < _last ? () => _choose(chosen + 1) : null,
        onDecrease: chosen > 0 ? () => _choose(chosen - 1) : null,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints room) =>
              GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapDown: (TapDownDetails finger) =>
                _read(finger.localPosition, room.maxWidth, isRtl),
            onTapUp: (_) => widget.onLetGo?.call(),
            onHorizontalDragUpdate: (DragUpdateDetails finger) =>
                _read(finger.localPosition, room.maxWidth, isRtl),
            onHorizontalDragEnd: (_) => widget.onLetGo?.call(),
            onHorizontalDragCancel: () => widget.onLetGo?.call(),
            child: SizedBox(
              height: widget.height,
              width: room.maxWidth,
              child: LavkooGrown(
                data: Object.hashAll(widget.bars),
                painted: (LavkooGrowth growth) =>
                    widget.painted(growth, chosen),
              ),
            ),
          ),
        ),
      ),
      if (widget.bars.any((LavkooBar bar) => bar.name != null))
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: CustomPaint(
              size: Size(
                  double.infinity, MediaQuery.textScalerOf(context).scale(18)),
              painter: _NamesUnderTheBars(
                bars: widget.bars,
                chosen: chosen,
                direction: Directionality.of(context),
                scaler: MediaQuery.textScalerOf(context),
                quiet: LavkooType.small.copyWith(color: palette.mutedText),
                lit: LavkooType.small.copyWith(
                    fontWeight: FontWeight.w700, color: palette.warning),
              ),
            ),
          ),
        ),
    ]);
  }
}

/// Every name in the middle under its bar, the outer ones kept inside the drawing. A name that would
/// touch another is left out: the chosen one, the last and the first are written before the rest.
class _NamesUnderTheBars extends CustomPainter {
  _NamesUnderTheBars({
    required this.bars,
    required this.chosen,
    required this.direction,
    required this.scaler,
    required this.quiet,
    required this.lit,
  });

  final List<LavkooBar> bars;
  final int chosen;
  final TextDirection direction;
  final TextScaler scaler;
  final TextStyle quiet;
  final TextStyle lit;

  static const double _apart = 10;

  @override
  void paint(Canvas canvas, Size size) {
    final List<int> named = <int>[
      for (final (int index, LavkooBar bar) in bars.indexed)
        if (bar.name != null) index,
    ];
    final List<Rect> written = <Rect>[];

    for (final int index in <int>{
      if (named.contains(chosen)) chosen,
      named.last,
      named.first,
      ...named,
    }) {
      final TextPainter name = TextPainter(
        text: TextSpan(
            text: bars[index].name, style: index == chosen ? lit : quiet),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final double along = size.width * (index + .5) / bars.length;
      final double middle =
          direction == TextDirection.rtl ? size.width - along : along;
      final Offset start = Offset(
          (middle - name.width / 2)
              .clamp(0, math.max(0, size.width - name.width)),
          0);
      final Rect place = start & name.size;
      if (written
          .every((Rect other) => !other.inflate(_apart).overlaps(place))) {
        name.paint(canvas, start);
        written.add(place);
      }
      name.dispose();
    }
  }

  @override
  bool shouldRepaint(_NamesUnderTheBars old) =>
      old.chosen != chosen ||
      old.direction != direction ||
      old.scaler != scaler ||
      old.quiet != quiet ||
      !listEquals(old.bars, bars);
}
