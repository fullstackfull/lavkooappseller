import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_spoken.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_state_mark.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/business_analytics_filter_data.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The road all orders come along, at the head of their list: every stop says how many stand there now,
/// and is pressed to see them. Behind the last door the road goes on in rose, to those that left it.
class OrderRoadWidget extends StatefulWidget {
  const OrderRoadWidget({
    super.key,
    required this.chosen,
    required this.onChosen,
    this.standing,
  });

  /// The number of the list that is shown, as `OrderController.orderTypeIndex` counts them.
  final int chosen;
  final ValueChanged<int> onChosen;

  /// Null until it was read: the road is drawn, and no count is guessed.
  final BusinessAnalyticsFilterDataModel? standing;

  @override
  State<OrderRoadWidget> createState() => _OrderRoadWidgetState();
}

@immutable
class _Stop {
  const _Stop(this.list, this.name, this.count, [this.status]);

  final int list;
  final String name;
  final int? count;

  /// Null for the place where all of them are seen together, which is no stop of the road.
  final String? status;
}

class _OrderRoadWidgetState extends State<OrderRoadWidget>
    with SingleTickerProviderStateMixin {
  static const double _margin = 12;

  final ScrollController _way = ScrollController();
  late final AnimationController _lit;
  List<_Box> _boxes = const <_Box>[];

  int get _place =>
      _stops.indexWhere((_Stop stop) => stop.list == widget.chosen);

  List<_Stop> get _stops {
    final BusinessAnalyticsFilterDataModel? counts = widget.standing;

    return <_Stop>[
      _Stop(0, getTranslated('all', context)!, counts?.all),
      _Stop(1, getTranslated('pending', context)!, counts?.pending, 'pending'),
      _Stop(7, getTranslated('confirmed', context)!, counts?.confirmed,
          'confirmed'),
      _Stop(2, getTranslated('processing', context)!, counts?.processing,
          'processing'),
      _Stop(8, getTranslated('out_for_delivery', context)!,
          counts?.outForDelivery, 'out_for_delivery'),
      _Stop(3, getTranslated('delivered', context)!, counts?.delivered,
          'delivered'),
      _Stop(
          4, getTranslated('returned', context)!, counts?.returned, 'returned'),
      _Stop(5, getTranslated('failed', context)!, counts?.failed, 'failed'),
      _Stop(6, getTranslated('cancelled', context)!, counts?.canceled,
          'canceled'),
    ];
  }

  @override
  void initState() {
    super.initState();
    _lit = AnimationController.unbounded(vsync: this);
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _bringIntoSight(isAtOnce: true));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_boxes.isEmpty) _lit.value = _place.toDouble();
  }

  @override
  void didUpdateWidget(OrderRoadWidget old) {
    super.didUpdateWidget(old);
    if (old.chosen == widget.chosen) return;
    if (LavkooMotion.isReducedByDevice(context)) {
      _lit.value = _place.toDouble();
    } else {
      _lit.follow(_place.toDouble(), LavkooMotion.tight);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _bringIntoSight());
  }

  @override
  void dispose() {
    _lit.dispose();
    _way.dispose();
    super.dispose();
  }

  void _bringIntoSight({bool isAtOnce = false}) {
    if (!mounted || !_way.hasClients || _boxes.isEmpty) return;
    final _Box box = _boxes[_place];
    final double to = (box.from +
            box.width / 2 +
            _margin -
            _way.position.viewportDimension / 2)
        .clamp(0, _way.position.maxScrollExtent);

    if (isAtOnce || LavkooMotion.isReducedByDevice(context)) {
      _way.jumpTo(to);
    } else {
      _way.animateTo(to,
          duration: LavkooMotion.lightOut, curve: LavkooMotion.travel);
    }
  }

  void _choose(int list) {
    if (list != widget.chosen) LavkooHaptics.selection();
    widget.onChosen(list);
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final List<_Stop> stops = _stops;
    final double letters = _measure(context, stops);

    return SingleChildScrollView(
      controller: _way,
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: _margin),
      child: CustomPaint(
        painter: _Way(
          lit: _lit,
          boxes: _boxes,
          first: 1,
          lastDoor: 5,
          palette: palette,
          isRtl: Directionality.of(context) == TextDirection.rtl,
        ),
        child: Row(children: <Widget>[
          for (final (int index, _Stop stop) in stops.indexed)
            _StopWidget(
              stop: stop,
              width: _boxes[index].width,
              letters: letters,
              isChosen: stop.list == widget.chosen,
              onTap: () => _choose(stop.list),
            ),
        ]),
      ),
    );
  }

  /// Gives every stop the room its name needs, and answers how high a name stands.
  double _measure(BuildContext context, List<_Stop> stops) {
    final TextPainter name = TextPainter(
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context));
    double from = 0;
    double height = 0;
    final List<_Box> boxes = <_Box>[];

    for (final _Stop stop in stops) {
      name
        ..text = TextSpan(text: stop.name, style: _StopWidget.lettersOfChosen)
        ..layout();
      final double width = math.max(64, name.width + 20);
      boxes.add(_Box(from, width));
      from += width;
      height = math.max(height, name.height);
    }
    name.dispose();
    _boxes = boxes;
    return height;
  }
}

/// Where a stop begins, counted from the start of the line, and how wide it is.
@immutable
class _Box {
  const _Box(this.from, this.width);

  final double from;
  final double width;

  double get middle => from + width / 2;

  @override
  bool operator ==(Object other) =>
      other is _Box && other.from == from && other.width == width;

  @override
  int get hashCode => Object.hash(from, width);
}

class _StopWidget extends StatelessWidget {
  const _StopWidget({
    required this.stop,
    required this.width,
    required this.letters,
    required this.isChosen,
    required this.onTap,
  });

  static const double count = 34;
  static const double above = 6;
  static const double mark = 26;

  static final TextStyle lettersOfChosen =
      LavkooType.small.copyWith(fontWeight: FontWeight.w800, height: 1.3);

  final _Stop stop;
  final double width;
  final double letters;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? status = stop.status;
    final String count = stop.count?.toString() ?? '';

    return Semantics(
      container: true,
      button: true,
      selected: isChosen,
      label: lavkooSpoken(<String?>[stop.name, count]),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: _Way.shapeOf(width),
          highlightColor: Colors.transparent,
          child: SizedBox(
            width: width,
            child: Column(children: <Widget>[
              const SizedBox(height: above),
              SizedBox(
                height: _StopWidget.count,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: AnimatedSwitcher(
                      duration: LavkooMotion.of(context).duration,
                      child: Text(count,
                          key: ValueKey<String>(count),
                          textDirection: TextDirection.ltr,
                          style: LavkooType.figure(23,
                              weight: isChosen ? 500 : 300,
                              color: isChosen
                                  ? palette.text
                                  : palette.secondText)),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: mark,
                child: Center(
                  child: status == null
                      ? Icon(Icons.layers_outlined,
                          size: 20,
                          color: isChosen ? palette.text : palette.mutedText)
                      : LavkooStateMark(LavkooState.ofOrder(status)),
                ),
              ),
              const SizedBox(height: 3),
              SizedBox(
                height: letters,
                child: Center(
                  child: Text(stop.name,
                      maxLines: 1,
                      style: isChosen
                          ? lettersOfChosen.copyWith(color: palette.text)
                          : lettersOfChosen.copyWith(
                              fontWeight: FontWeight.w600,
                              color: palette.mutedText)),
                ),
              ),
              const SizedBox(height: 10),
            ]),
          ),
        ),
      ),
    );
  }
}

/// The road under the marks, and the lit niche around the stop that is shown.
class _Way extends CustomPainter {
  _Way({
    required this.lit,
    required this.boxes,
    required this.first,
    required this.lastDoor,
    required this.palette,
    required this.isRtl,
  }) : super(repaint: lit);

  static const double _markRadius = 12;

  final Animation<double> lit;
  final List<_Box> boxes;

  /// The stop where the road begins, and the door at which it ends.
  final int first;
  final int lastDoor;
  final LavkooPalette palette;
  final bool isRtl;

  static BorderRadius shapeOf(double width) => BorderRadius.vertical(
      top: Radius.circular(math.min(width / 2, 38)),
      bottom: const Radius.circular(16));

  @override
  void paint(Canvas canvas, Size size) {
    double x(double along) => isRtl ? size.width - along : along;
    const double y =
        _StopWidget.above + _StopWidget.count + _StopWidget.mark / 2;

    _paintNiche(canvas, size, x);

    final Paint line = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2;
    for (int stop = first; stop < boxes.length - 1; stop++) {
      final double from = boxes[stop].middle + _markRadius;
      final double to = boxes[stop + 1].middle - _markRadius;
      if (stop < lastDoor) {
        canvas
          ..drawLine(
              Offset(x(from), y),
              Offset(x(to), y),
              line
                ..strokeWidth = 9
                ..color = palette.accent.withValues(alpha: .09))
          ..drawLine(
              Offset(x(from), y),
              Offset(x(to), y),
              line
                ..strokeWidth = 2
                ..color = palette.accent);
      } else {
        for (double at = from + 2; at < to; at += 7) {
          canvas.drawCircle(Offset(x(at), y), 1.3,
              Paint()..color = palette.errorMark.withValues(alpha: .7));
        }
      }
    }
  }

  void _paintNiche(Canvas canvas, Size size, double Function(double) x) {
    final double place = lit.value.clamp(0, boxes.length - 1);
    final _Box here = boxes[place.floor()];
    final _Box next = boxes[place.ceil()];
    final double part = place - place.floor();
    final double from = ui.lerpDouble(here.from, next.from, part)!;
    final double width = ui.lerpDouble(here.width, next.width, part)!;
    final Rect box =
        Rect.fromLTWH(isRtl ? x(from) - width : x(from), 0, width, size.height);
    final RRect niche = shapeOf(width).toRRect(box.deflate(.75));

    canvas
      ..drawRRect(
          niche,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                palette.accent.withValues(alpha: .05),
                palette.accent.withValues(alpha: .24),
              ],
            ).createShader(box))
      ..drawRRect(
          niche,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..color = palette.accent);
  }

  @override
  bool shouldRepaint(_Way old) =>
      old.palette != palette ||
      old.isRtl != isRtl ||
      old.boxes.length != boxes.length ||
      old.boxes.last != boxes.last;
}
