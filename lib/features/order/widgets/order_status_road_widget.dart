import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_state_mark.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// Where an order can stand, down a road from the first step to the door, and under it the three ways it
/// can leave that road. A light lies on the one that is chosen and travels to the next.
class OrderStatusRoadWidget extends StatelessWidget {
  const OrderStatusRoadWidget({
    super.key,
    required this.statuses,
    required this.now,
    required this.chosen,
    required this.onChosen,
  });

  /// Those the server takes for this order.
  final List<String> statuses;

  /// Where the order stands, whatever was chosen since.
  final String? now;
  final String? chosen;

  /// Null where it can no longer be moved.
  final ValueChanged<String>? onChosen;

  static const Set<String> _exits = <String>{'returned', 'failed', 'canceled'};
  static const double _row = 48;

  @override
  Widget build(BuildContext context) {
    final List<String> road = <String>[
      for (final String status in statuses)
        if (!_exits.contains(status)) status,
    ];
    final List<String> exits = <String>[
      for (final String status in statuses)
        if (_exits.contains(status)) status,
    ];
    final int at = road.indexOf(chosen ?? '');
    final double row =
        _row * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SizedBox(
          height: row * road.length,
          child: Stack(children: <Widget>[
            Positioned.fill(child: _Road(stops: road.length, row: row)),
            if (at >= 0)
              AnimatedPositionedDirectional(
                duration: LavkooMotion.of(context).duration,
                curve: LavkooMotion.curve,
                top: at * row,
                start: 0,
                end: 0,
                height: row,
                child: const _Light(),
              ),
            Column(children: <Widget>[
              for (final String status in road)
                SizedBox(
                  height: row,
                  child: _Stop(
                    status: status,
                    isNow: status == now,
                    isChosen: status == chosen,
                    onTap: _choose(status),
                  ),
                ),
            ]),
          ]),
        ),
        if (exits.isNotEmpty) ...<Widget>[
          const SizedBox(height: 14),
          Text(getTranslated('it_did_not_reach_the_customer', context)!,
              style: LavkooType.note
                  .copyWith(color: LavkooPalette.of(context).mutedText)),
          const SizedBox(height: 8),
          Row(spacing: 8, children: <Widget>[
            for (final String status in exits)
              Expanded(
                child: _Exit(
                  status: status,
                  isChosen: status == chosen,
                  onTap: _choose(status),
                ),
              ),
          ]),
        ],
      ],
    );
  }

  VoidCallback? _choose(String status) => onChosen == null
      ? null
      : () {
          LavkooHaptics.selection();
          onChosen!(status);
        };
}

/// The light under the chosen stop.
class _Light extends StatelessWidget {
  const _Light();

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(LavkooShape.inner),
        border: Border.all(color: palette.accent, width: 1.4),
        gradient: LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: <Color>[
            palette.accent.withValues(alpha: .24),
            palette.accent.withValues(alpha: .05),
          ],
        ),
      ),
    );
  }
}

class _Road extends StatelessWidget {
  const _Road({required this.stops, required this.row});

  final int stops;
  final double row;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _RoadPainter(
          stops: stops,
          row: row,
          color: LavkooPalette.of(context).accent,
          isRtl: Directionality.of(context) == TextDirection.rtl,
        ),
      );
}

class _RoadPainter extends CustomPainter {
  const _RoadPainter({
    required this.stops,
    required this.row,
    required this.color,
    required this.isRtl,
  });

  final int stops;
  final double row;
  final Color color;
  final bool isRtl;

  static const double _mark = 13;

  @override
  void paint(Canvas canvas, Size size) {
    final double x = isRtl ? size.width - _Stop.middle : _Stop.middle;
    final Paint line = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: .55);

    for (int stop = 0; stop < stops - 1; stop++) {
      canvas.drawLine(Offset(x, row * (stop + .5) + _mark),
          Offset(x, row * (stop + 1.5) - _mark), line);
    }
  }

  @override
  bool shouldRepaint(_RoadPainter old) =>
      old.stops != stops ||
      old.row != row ||
      old.color != color ||
      old.isRtl != isRtl;
}

class _Stop extends StatelessWidget {
  const _Stop({
    required this.status,
    required this.isNow,
    required this.isChosen,
    required this.onTap,
  });

  /// From the edge to the road.
  static const double middle = 26;

  final String status;
  final bool isNow;
  final bool isChosen;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      button: true,
      selected: isChosen,
      enabled: onTap != null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(LavkooShape.inner),
        child: Row(children: <Widget>[
          SizedBox(
              width: middle * 2,
              child: Center(
                  child:
                      LavkooStateMark(LavkooState.ofOrder(status), size: 20))),
          Expanded(
            child: Text(getTranslated(status, context)!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: LavkooType.words(
                    15.5,
                    isChosen ? FontWeight.w800 : FontWeight.w500,
                    isChosen || isNow ? palette.text : palette.secondText)),
          ),
          if (isNow)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 14),
              child: Text(getTranslated('as_it_is_now', context)!,
                  style: LavkooType.small.copyWith(color: palette.mutedText)),
            ),
        ]),
      ),
    );
  }
}

class _Exit extends StatelessWidget {
  const _Exit(
      {required this.status, required this.isChosen, required this.onTap});

  final String status;
  final bool isChosen;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final BorderRadius corners = BorderRadius.circular(LavkooShape.inner);

    return Semantics(
      button: true,
      selected: isChosen,
      enabled: onTap != null,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: corners,
          child: AnimatedContainer(
            duration: LavkooMotion.of(context).duration,
            curve: LavkooMotion.curve,
            constraints: const BoxConstraints(minHeight: LavkooShape.touch),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isChosen ? palette.errorSoft : null,
              borderRadius: corners,
              border: Border.all(
                  color: isChosen ? palette.errorMark : palette.strongBorder,
                  width: isChosen ? 1.6 : 1),
            ),
            child: Text(getTranslated(status, context)!,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: LavkooType.small.copyWith(
                    height: 1.25,
                    color: isChosen ? palette.error : palette.secondText)),
          ),
        ),
      ),
    );
  }
}
