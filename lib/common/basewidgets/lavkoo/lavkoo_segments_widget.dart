import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_letters.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// Two to four ways to look at the same thing, one lit: a period, a currency, a part of a page. The lit
/// pill travels to what is chosen. For more of them, or for words of very different lengths, there is
/// `LavkooChoicesWidget`.
class LavkooSegmentsWidget<T> extends StatefulWidget {
  const LavkooSegmentsWidget({
    super.key,
    required this.segments,
    required this.chosen,
    required this.onChosen,
    this.isWide = true,
    this.height = LavkooShape.touch,
  });

  /// Each segment and the word it is offered with.
  final Map<T, String> segments;

  /// None is lit where this is not one of them.
  final T? chosen;
  final ValueChanged<T> onChosen;

  /// As wide as the page, or as wide as its words.
  final bool isWide;
  final double height;

  @override
  State<LavkooSegmentsWidget<T>> createState() =>
      _LavkooSegmentsWidgetState<T>();
}

class _LavkooSegmentsWidgetState<T> extends State<LavkooSegmentsWidget<T>>
    with SingleTickerProviderStateMixin {
  static const double _inset = 4;

  /// Where the lit pill is, counted in segments.
  late final AnimationController _pill = AnimationController.unbounded(
      vsync: this, value: (_placeOf(widget) ?? 0).toDouble());

  int? _placeOf(LavkooSegmentsWidget<T> of) {
    final int place = of.segments.keys
        .toList()
        .indexWhere((T segment) => segment == of.chosen);
    return place < 0 ? null : place;
  }

  @override
  void didUpdateWidget(LavkooSegmentsWidget<T> old) {
    super.didUpdateWidget(old);
    final int? place = _placeOf(widget);
    final int? before = _placeOf(old);
    final bool isAnotherRow = old.segments.length != widget.segments.length;
    if (place == null || (place == before && !isAnotherRow)) return;

    final double goal = place.toDouble();
    if (LavkooMotion.isReducedByDevice(context) ||
        isAnotherRow ||
        before == null) {
      _pill
        ..stop()
        ..value = goal;
    } else {
      _pill.follow(goal, LavkooMotion.tight);
    }
  }

  @override
  void dispose() {
    _pill.dispose();
    super.dispose();
  }

  void _choose(T segment) {
    if (segment == widget.chosen) return;
    LavkooHaptics.selection();
    widget.onChosen(segment);
  }

  /// The edges of the page and of the track, which no segment has.
  static const double _edges = 40;

  /// What part of the width each segment has. All the same, unless a long word would then be written smaller than the
  /// short one beside it.
  List<double> _sharesOf(BuildContext context) {
    final List<double> widths = <double>[
      for (final String word in widget.segments.values)
        LavkooLetters.widestLine(context, <String>[word], LavkooType.label) +
            _Segment.beside * 2,
    ];
    final double share =
        (MediaQuery.sizeOf(context).width - _edges) / widths.length;
    if (widths.every((double wide) => wide <= share)) {
      return List<double>.filled(widths.length, 1 / widths.length);
    }
    final double whole =
        widths.fold(0, (double sum, double wide) => sum + wide);

    return <double>[for (final double wide in widths) wide / whole];
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LavkooLight light = LavkooLight.of(context);
    final bool isOneLit = _placeOf(widget) != null;
    final List<double> shares = _sharesOf(context);

    final Widget track = Container(
      height: widget.height,
      padding: const EdgeInsets.all(_inset),
      decoration: BoxDecoration(
          color: palette.fill,
          borderRadius: BorderRadius.circular(LavkooShape.button)),
      child: CustomPaint(
        painter: _Pill(
          at: _pill,
          shares: isOneLit ? shares : const <double>[],
          light: light,
          isRtl: Directionality.of(context) == TextDirection.rtl,
        ),
        child: Row(children: <Widget>[
          for (final (int index, MapEntry<T, String> segment)
              in widget.segments.entries.indexed)
            Expanded(
              flex: (shares[index] * 1000).round(),
              child: _Segment(
                word: segment.value,
                index: index,
                pill: _pill,
                isChosen: segment.key == widget.chosen,
                quiet: palette.secondText,
                lit: isOneLit ? light.onLamp : palette.secondText,
                onTap: () => _choose(segment.key),
              ),
            ),
        ]),
      ),
    );

    return widget.isWide ? track : IntrinsicWidth(child: track);
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.word,
    required this.index,
    required this.pill,
    required this.isChosen,
    required this.quiet,
    required this.lit,
    required this.onTap,
  });

  final String word;
  final int index;
  final Animation<double> pill;
  final bool isChosen;
  final Color quiet;
  final Color lit;
  final VoidCallback onTap;

  /// The room on either side of a word.
  static const double beside = 9;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isChosen,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        highlightColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: beside),
          child: Center(
            child: AnimatedBuilder(
              animation: pill,
              builder: (BuildContext context, Widget? child) => FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(word,
                    maxLines: 1,
                    style: LavkooType.label.copyWith(
                        color: Color.lerp(quiet, lit,
                            (1 - (pill.value - index).abs()).clamp(0, 1)))),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Pill extends CustomPainter {
  _Pill({
    required this.at,
    required this.shares,
    required this.light,
    required this.isRtl,
  }) : super(repaint: at);

  final AnimationController at;

  /// The part of the width of each segment, none where none is lit.
  final List<double> shares;
  final LavkooLight light;
  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (shares.isEmpty) return;
    final int last = shares.length - 1;
    final int before =
        at.value.floor().clamp(0, last > 0 ? last - 1 : 0).toInt();
    final int after = last > 0 ? before + 1 : 0;
    final double between = at.value - before;
    final double wide =
        size.width * lerpDouble(shares[before], shares[after], between)!;
    final double haste =
        at.isAnimating ? (at.velocity.abs() / 16).clamp(0, 1) : 0;
    final double along =
        size.width * lerpDouble(_middleOf(before), _middleOf(after), between)!;
    final Rect box = Rect.fromCenter(
        center: Offset(isRtl ? size.width - along : along, size.height / 2),
        width: wide,
        height: lerpDouble(size.height, size.height - 6, haste)!);
    final RRect pill =
        RRect.fromRectAndRadius(box, Radius.circular(box.height / 2));

    canvas
      ..drawRRect(pill, Paint()..shader = light.lampGradient.createShader(box))
      ..drawRRect(
          pill.deflate(.5),
          Paint()
            ..style = PaintingStyle.stroke
            ..color = light.lampEdge);
  }

  double _middleOf(int segment) =>
      shares
          .take(segment)
          .fold(0.0, (double sum, double share) => sum + share) +
      shares[segment] / 2;

  @override
  bool shouldRepaint(_Pill old) =>
      !listEquals(old.shares, shares) ||
      old.light != light ||
      old.isRtl != isRtl;
}
