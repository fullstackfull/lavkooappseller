import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_under.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_spoken.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_state_mark.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_wayside_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// A place on the way of one order, or of one form.
@immutable
class LavkooStep {
  const LavkooStep({required this.icon, required this.name});

  final IconData icon;
  final String name;
}

/// The way of one order from its first step to its door, or of a form from its first page to its last:
/// what lies behind is joined by a line, the step it stands at is lit, and what lies ahead is dotted.
/// When it takes a step the light travels there.
///
/// For the way of all orders with their counts there is `LavkooRoadWidget`.
class LavkooJourneyWidget extends StatefulWidget {
  const LavkooJourneyWidget({
    super.key,
    required this.steps,
    required this.at,
    this.left,
  });

  /// The way of an order as the server names where it stands. One that was cancelled, sent back or failed
  /// left its way: the server does not say after which step, so none is drawn but the first.
  factory LavkooJourneyWidget.ofOrder(BuildContext context, String? status,
      {Key? key}) {
    LavkooStep step(String name, String words) => LavkooStep(
        icon: LavkooState.ofOrder(name).icon,
        name: getTranslated(words, context)!);
    final bool hasLeft = LavkooState.ofOrder(status) == LavkooState.gone;
    final int at = switch (status) {
      'confirmed' => 1,
      'processing' || 'processed' => 2,
      'out_for_delivery' => 3,
      'delivered' => 4,
      _ => 0,
    };

    return LavkooJourneyWidget(
      key: key,
      at: at,
      steps: <LavkooStep>[
        step('pending', 'pending'),
        step('confirmed', 'confirmed'),
        step('processing', 'processing'),
        step('out_for_delivery', 'out_for_delivery'),
        step('delivered', 'delivered'),
      ],
      left: hasLeft
          ? step(
              status!,
              switch (status) {
                'canceled' => 'cancelled',
                'failed' => 'failed_title',
                _ => 'returned',
              })
          : null,
    );
  }

  final List<LavkooStep> steps;

  /// The place in [steps] it stands at.
  final int at;

  /// How it left its way after [at]. What lay ahead is then not drawn any more.
  final LavkooStep? left;

  @override
  State<LavkooJourneyWidget> createState() => _LavkooJourneyWidgetState();
}

class _LavkooJourneyWidgetState extends State<LavkooJourneyWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _place =
      AnimationController.unbounded(vsync: this, value: widget.at.toDouble());

  @override
  void didUpdateWidget(LavkooJourneyWidget old) {
    super.didUpdateWidget(old);
    if (old.at == widget.at) return;
    if (LavkooMotion.isReducedByDevice(context)) {
      _place.value = widget.at.toDouble();
    } else {
      _place.follow(widget.at.toDouble(), LavkooMotion.following(9));
    }
  }

  @override
  void dispose() {
    _place.dispose();
    super.dispose();
  }

  List<LavkooStep> get _drawn => <LavkooStep>[
        if (widget.left == null)
          ...widget.steps
        else ...<LavkooStep>[
          ...widget.steps.take(widget.at + 1),
          widget.left!,
        ],
      ];

  bool _isWhereItLeft(int index) =>
      widget.left != null && index == widget.at + 1;

  @override
  Widget build(BuildContext context) {
    final List<LavkooStep> steps = _drawn;

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: lavkooSpoken(<String?>[
        widget.steps[widget.at].name,
        widget.left?.name,
      ]),
      value: widget.left == null
          ? '${widget.at + 1} / ${widget.steps.length}'
          : null,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints room) {
          final double place = room.maxWidth / steps.length;
          final LavkooNamesUnder names = LavkooNamesUnder.fitting(context,
              names: steps.map((LavkooStep step) => step.name),
              style: LavkooType.small,
              place: place);

          return names == LavkooNamesUnder.nowhere
              ? _under(context, steps)
              : _beside(context, steps, names, place);
        },
      ),
    );
  }

  Widget _beside(BuildContext context, List<LavkooStep> steps,
      LavkooNamesUnder names, double place) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(children: <Widget>[
      CustomPaint(
        painter: _Between(
          place: _place,
          steps: steps.length,
          left: widget.left == null ? null : widget.at + 1,
          palette: palette,
          isRtl: Directionality.of(context) == TextDirection.rtl,
        ),
        child: Row(children: <Widget>[
          for (final (int index, LavkooStep step) in steps.indexed)
            Expanded(child: Center(child: _niche(index, step))),
        ]),
      ),
      const SizedBox(height: 9),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (final (int index, LavkooStep step) in steps.indexed)
            Expanded(
              child: LavkooNameUnder(step.name,
                  set: names,
                  index: index,
                  count: steps.length,
                  place: place,
                  style: _nameOf(index, palette)),
            ),
        ],
      ),
    ]);
  }

  Widget _under(BuildContext context, List<LavkooStep> steps) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (final (int index, LavkooStep step) in steps.indexed)
          LavkooWaysideWidget(
            markSize: _Niche.width,
            mark: _niche(index, step),
            on: index == steps.length - 1
                ? LavkooRoadOn.ends
                : index < widget.at
                    ? LavkooRoadOn.travelled
                    : LavkooRoadOn.ahead,
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(step.name, style: _nameOf(index, palette)),
            ),
          ),
      ],
    );
  }

  TextStyle _nameOf(int index, LavkooPalette palette) => _isWhereItLeft(index)
      ? LavkooType.small.copyWith(color: palette.error)
      : index == widget.at && widget.left == null
          ? LavkooType.small
              .copyWith(fontWeight: FontWeight.w800, color: palette.text)
          : LavkooType.small.copyWith(color: palette.mutedText);

  Widget _niche(int index, LavkooStep step) => AnimatedBuilder(
        animation: _place,
        builder: (BuildContext context, _) => _Niche(
          icon: step.icon,
          light: widget.left != null
              ? 0
              : (1 - (_place.value - index).abs()).clamp(0, 1),
          isBehind: _place.value >= index - .001,
          isWrong: _isWhereItLeft(index),
        ),
      );
}

/// A small niche with the picture of a step in it, lit as far as [light] says.
class _Niche extends StatelessWidget {
  const _Niche({
    required this.icon,
    required this.light,
    required this.isBehind,
    required this.isWrong,
  });

  static const double width = 40;
  static const double height = 44;

  final IconData icon;
  final double light;
  final bool isBehind;
  final bool isWrong;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LavkooLight lights = LavkooLight.of(context);
    const BorderRadius shape = BorderRadius.vertical(
        top: Radius.circular(width / 2), bottom: Radius.circular(13));
    final Color rest = isWrong
        ? palette.error
        : isBehind
            ? palette.warning
            : palette.mutedText;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: shape,
        color: isWrong
            ? palette.errorSoft
            : isBehind
                ? palette.accent.withValues(alpha: .13)
                : palette.fill,
        border: Border.all(
            color: isWrong
                ? palette.errorMark
                : isBehind
                    ? palette.accent
                    : palette.strongBorder),
      ),
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: <Widget>[
          if (light > 0)
            Opacity(
              opacity: light,
              child: DecoratedBox(
                decoration: BoxDecoration(
                    borderRadius: shape,
                    gradient: lights.lampGradient,
                    boxShadow: lights.lampShadow),
              ),
            ),
          Icon(icon, size: 19, color: Color.lerp(rest, lights.onLamp, light)),
        ],
      ),
    );
  }
}

/// The way between the niches: a line as far as it was gone, dots as far as it was not.
class _Between extends CustomPainter {
  _Between({
    required this.place,
    required this.steps,
    required this.left,
    required this.palette,
    required this.isRtl,
  }) : super(repaint: place);

  static const double _gap = 5;
  static const double _step = 7;

  final Animation<double> place;
  final int steps;

  /// The place where it left the way.
  final int? left;
  final LavkooPalette palette;
  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    final double slot = size.width / steps;
    final double y = size.height / 2;
    double x(double along) => isRtl ? size.width - along : along;

    for (int index = 0; index < steps - 1; index++) {
      final double from = slot * (index + .5) + _Niche.width / 2 + _gap;
      final double to = slot * (index + 1.5) - _Niche.width / 2 - _gap;
      if (to <= from) continue;
      final double gone = left == index + 1
          ? to
          : from + (to - from) * (place.value - index).clamp(0, 1);

      if (gone > from) {
        canvas.drawLine(
            Offset(x(from), y),
            Offset(x(gone), y),
            Paint()
              ..strokeWidth = 2
              ..strokeCap = StrokeCap.round
              ..color = left == index + 1 ? palette.errorMark : palette.accent);
      }
      final int dots = math.max(1, (to - from) ~/ _step);
      for (int dot = 0; dot < dots; dot++) {
        final double along = from + (to - from) * (dot + .5) / dots;
        if (along <= gone) continue;
        canvas.drawCircle(
            Offset(x(along), y), 1.4, Paint()..color = palette.mutedText);
      }
    }
  }

  @override
  bool shouldRepaint(_Between old) =>
      old.steps != steps ||
      old.left != left ||
      old.palette != palette ||
      old.isRtl != isRtl;
}
