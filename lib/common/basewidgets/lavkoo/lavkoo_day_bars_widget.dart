import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One bar: a day, an hour, a month.
@immutable
class LavkooBar {
  const LavkooBar({
    required this.value,
    required this.spoken,
    this.name,
    this.before,
  });

  /// How high it stands beside the others. Null is one that has not come yet: its place is there, and
  /// nothing stands in it.
  final num? value;

  /// The same place in the period before, drawn as a small level across the bar.
  final num? before;

  /// What is heard for it: the day and its figure as it is written.
  final String spoken;

  /// The word under it. Not every bar needs one.
  final String? name;

  @override
  bool operator ==(Object other) =>
      other is LavkooBar &&
      other.value == value &&
      other.before == before &&
      other.name == name;

  @override
  int get hashCode => Object.hash(value, before, name);
}

/// Days side by side. A finger that is laid on them or drawn over them reads any of them; the one that is
/// read stands in the lamp.
class LavkooDayBarsWidget extends StatefulWidget {
  const LavkooDayBarsWidget({
    super.key,
    required this.bars,
    required this.chosen,
    required this.onChosen,
    required this.label,
    this.onLetGo,
    this.height = 138,
  });

  final List<LavkooBar> bars;
  final int chosen;
  final ValueChanged<int> onChosen;

  /// What all of the bars together show, for whoever hears the page.
  final String label;

  /// The finger has left the bars.
  final VoidCallback? onLetGo;
  final double height;

  @override
  State<LavkooDayBarsWidget> createState() => _LavkooDayBarsWidgetState();
}

class _LavkooDayBarsWidgetState extends State<LavkooDayBarsWidget> {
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
                painted: (LavkooGrowth growth) => _Bars(
                  bars: widget.bars,
                  chosen: chosen,
                  palette: palette,
                  light: LavkooLight.of(context),
                  isRtl: isRtl,
                  growth: growth,
                ),
              ),
            ),
          ),
        ),
      ),
      if (widget.bars.any((LavkooBar bar) => bar.name != null))
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: ExcludeSemantics(
            child: SizedBox(
              height: 18,
              child: CustomMultiChildLayout(
                delegate: _UnderTheBars(
                    bars: widget.bars.length, isRtl: isRtl, names: _named),
                children: <Widget>[
                  for (final int index in _named)
                    LayoutId(
                      id: index,
                      child: Text(widget.bars[index].name!,
                          maxLines: 1,
                          style: LavkooType.small.copyWith(
                              fontWeight: index == chosen
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: index == chosen
                                  ? palette.warning
                                  : palette.mutedText)),
                    ),
                ],
              ),
            ),
          ),
        ),
    ]);
  }

  List<int> get _named => <int>[
        for (final (int index, LavkooBar bar) in widget.bars.indexed)
          if (bar.name != null) index,
      ];
}

/// Every name in the middle under its bar, the outer ones kept inside the drawing.
class _UnderTheBars extends MultiChildLayoutDelegate {
  _UnderTheBars({required this.bars, required this.isRtl, required this.names});

  final int bars;
  final bool isRtl;
  final List<int> names;

  @override
  void performLayout(Size size) {
    for (final int name in names) {
      if (!hasChild(name)) continue;
      final Size word = layoutChild(name, BoxConstraints.loose(size));
      final double along = size.width * (name + .5) / bars;
      final double middle = isRtl ? size.width - along : along;
      positionChild(
          name,
          Offset(
              (middle - word.width / 2)
                  .clamp(0, math.max(0, size.width - word.width)),
              0));
    }
  }

  @override
  bool shouldRelayout(_UnderTheBars old) =>
      old.bars != bars || old.isRtl != isRtl || old.names != names;
}

class _Bars extends CustomPainter {
  _Bars({
    required this.bars,
    required this.chosen,
    required this.palette,
    required this.light,
    required this.isRtl,
    required this.growth,
  }) : super(repaint: growth.way);

  final List<LavkooBar> bars;
  final int chosen;
  final LavkooPalette palette;
  final LavkooLight light;
  final bool isRtl;
  final LavkooGrowth growth;

  @override
  void paint(Canvas canvas, Size size) {
    final double most = bars.fold(
        1e-9,
        (double most, LavkooBar bar) => math.max(
            most, math.max(bar.value ?? 0, bar.before ?? 0).toDouble()));
    final double room = size.width / bars.length;
    final double width = math.min(room - math.min(5, room * .22), 30);

    for (final (int index, LavkooBar bar) in bars.indexed) {
      final double along = room * (index + .5);
      final double middle = isRtl ? size.width - along : along;
      final Rect track = Rect.fromCenter(
          center: Offset(middle, size.height / 2),
          width: width,
          height: size.height);
      _paintBar(canvas, track, bar, most,
          isChosen: index == chosen, grown: growth.of(index));
    }
  }

  void _paintBar(Canvas canvas, Rect track, LavkooBar bar, double most,
      {required bool isChosen, required double grown}) {
    final Radius round = Radius.circular(track.width / 2);
    final RRect outline = RRect.fromRectAndRadius(track, round);
    if (isChosen) {
      canvas
        ..drawRRect(
            outline.inflate(2),
            Paint()
              ..color = palette.accent.withValues(alpha: .42)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 13))
        ..drawRRect(
            outline,
            Paint()
              ..color = Color.alphaBlend(palette.accent.withValues(alpha: .2),
                  light.stage.last.withValues(alpha: 1)))
        ..drawRRect(
            outline.deflate(.75),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5
              ..color = palette.accent);
    } else {
      canvas.drawRRect(outline, Paint()..color = palette.fill);
    }

    final double inset = track.width > 16 ? 3 : 2;
    final Rect hollow = track.deflate(inset);
    final double value = (bar.value ?? 0).toDouble();
    if (value > 0) {
      final double height =
          math.max(value / most * hollow.height * grown, hollow.width * .5);
      final Rect liquid = Rect.fromLTRB(
          hollow.left, hollow.bottom - height, hollow.right, hollow.bottom);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              liquid, Radius.circular(math.min(hollow.width / 2, height / 2))),
          Paint()
            ..shader = (isChosen ? light.chosenBarGradient : light.barGradient)
                .createShader(liquid));
    }

    final num? before = bar.before;
    if (before == null || before <= 0) return;
    final double level = hollow.bottom - before / most * hollow.height * grown;
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(track.center.dx, level),
                width: track.width - 2,
                height: 2),
            const Radius.circular(1)),
        Paint()..color = palette.text.withValues(alpha: .86));
  }

  @override
  bool shouldRepaint(_Bars old) =>
      old.bars != bars ||
      old.chosen != chosen ||
      old.palette != palette ||
      old.isRtl != isRtl;
}
