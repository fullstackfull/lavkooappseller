import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_under.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_way.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_wayside_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_page_transitions.dart';

/// A place on the road of the orders, and how many stand there now.
@immutable
class LavkooStop {
  const LavkooStop({required this.name, required this.count, this.onTap});

  final String name;

  /// As it is written, thousands apart.
  final String count;
  final VoidCallback? onTap;
}

/// The way of all orders in one line: the stops an order comes past, and the exits by which some leave
/// it. Every one of them is pressed to see the orders that stand there.
class LavkooRoadWidget extends StatelessWidget {
  const LavkooRoadWidget({
    super.key,
    required this.stops,
    this.exits = const <LavkooStop>[],
  });

  final List<LavkooStop> stops;
  final List<LavkooStop> exits;

  static const double _countHeight = 32;
  static const double _lineHeight = 38;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (BuildContext context, BoxConstraints room) {
          final double place = room.maxWidth / stops.length;
          final LavkooNamesUnder names = LavkooNamesUnder.fitting(context,
              names: stops.map((LavkooStop stop) => stop.name),
              style: LavkooType.small,
              place: place);

          return names == LavkooNamesUnder.nowhere
              ? _down()
              : _across(context, names, place);
        },
      );

  Widget _across(BuildContext context, LavkooNamesUnder names, double place) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    return Column(children: <Widget>[
      Stack(children: <Widget>[
        Positioned(
          top: _countHeight,
          left: 0,
          right: 0,
          height: _lineHeight,
          child: LavkooGrown(
            data: stops.length,
            painted: (LavkooGrowth growth) => _Road(
                stops: stops.length,
                palette: palette,
                isRtl: isRtl,
                growth: growth),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (final (int index, LavkooStop stop) in stops.indexed)
              Expanded(
                child: _Stop(
                  stop: stop,
                  name: LavkooNameUnder(stop.name,
                      set: names,
                      index: index,
                      count: stops.length,
                      place: place,
                      style: LavkooType.small
                          .copyWith(height: 1.25, color: palette.secondText)),
                ),
              ),
          ],
        ),
      ]),
      if (exits.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(spacing: 8, children: <Widget>[
            for (final LavkooStop exit in exits)
              Expanded(child: _Exit(exit: exit)),
          ]),
        ),
    ]);
  }

  /// For somebody who reads in letters so large that no name fits beside the next.
  Widget _down() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final (int index, LavkooStop stop) in stops.indexed)
            _StopBelow(
                stop: stop,
                isFirst: index == 0,
                isLast: index == stops.length - 1),
          for (final LavkooStop exit in exits)
            Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _Exit(exit: exit)),
        ],
      );
}

class _Stop extends StatelessWidget {
  const _Stop({required this.stop, required this.name});

  final LavkooStop stop;
  final Widget name;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      button: stop.onTap != null,
      label: '${stop.name}: ${stop.count}',
      excludeSemantics: true,
      onTap: stop.onTap,
      child: _Pressed(
        onTap: stop.onTap,
        corner: 18,
        child: Column(children: <Widget>[
          SizedBox(
            height: LavkooRoadWidget._countHeight,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(stop.count,
                    textDirection: TextDirection.ltr,
                    style: LavkooType.figure(20, color: palette.text)),
              ),
            ),
          ),
          const SizedBox(height: LavkooRoadWidget._lineHeight),
          Padding(padding: const EdgeInsets.only(bottom: 6), child: name),
        ]),
      ),
    );
  }
}

class _StopBelow extends StatelessWidget {
  const _StopBelow(
      {required this.stop, required this.isFirst, required this.isLast});

  final LavkooStop stop;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      button: stop.onTap != null,
      label: '${stop.name}: ${stop.count}',
      excludeSemantics: true,
      onTap: stop.onTap,
      child: _Pressed(
        onTap: stop.onTap,
        corner: 18,
        child: LavkooWaysideWidget(
          on: isLast ? LavkooRoadOn.ends : LavkooRoadOn.travelled,
          mark: Container(
            width: 13,
            height: 13,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isFirst ? palette.accentBright : palette.background,
                border: Border.all(color: palette.accent, width: 2)),
          ),
          child: Row(spacing: 12, children: <Widget>[
            Expanded(
              child: Text(stop.name,
                  style: LavkooType.label.copyWith(color: palette.secondText)),
            ),
            Text(stop.count,
                textDirection: TextDirection.ltr,
                style: LavkooType.figure(22, color: palette.text)),
          ]),
        ),
      ),
    );
  }
}

/// Where orders leave the road: a rose bend, a small count, a word.
class _Exit extends StatelessWidget {
  const _Exit({required this.exit});

  final LavkooStop exit;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      button: exit.onTap != null,
      label: '${exit.name}: ${exit.count}',
      excludeSemantics: true,
      onTap: exit.onTap,
      child: _Pressed(
        onTap: exit.onTap,
        corner: 24,
        child: Container(
          constraints: const BoxConstraints(minHeight: LavkooShape.touch),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: palette.errorMark.withValues(alpha: .34)),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(children: <Widget>[
              Text(exit.count,
                  textDirection: TextDirection.ltr,
                  style: LavkooType.figure(17, color: palette.error)),
              const SizedBox(width: 7),
              Text(exit.name,
                  style: LavkooType.small.copyWith(color: palette.secondText)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Pressed extends StatelessWidget {
  const _Pressed(
      {required this.onTap, required this.corner, required this.child});

  final VoidCallback? onTap;
  final double corner;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: Builder(
          builder: (BuildContext pressed) => InkWell(
            borderRadius: BorderRadius.circular(corner),
            highlightColor: Colors.transparent,
            onTap: onTap == null
                ? null
                : () {
                    LavkooHaptics.light();
                    LavkooOpening.touched(pressed);
                    onTap!();
                  },
            child: child,
          ),
        ),
      );
}

class _Road extends CustomPainter {
  _Road({
    required this.stops,
    required this.palette,
    required this.isRtl,
    required this.growth,
  }) : super(repaint: growth.way);

  final int stops;
  final LavkooPalette palette;
  final bool isRtl;
  final LavkooGrowth growth;

  @override
  void paint(Canvas canvas, Size size) {
    double x(double along) => isRtl ? size.width - along : along;
    final double room = size.width / stops;
    final List<Offset> places = <Offset>[
      for (int stop = 0; stop < stops; stop++)
        Offset(x(room * (stop + .5)), size.height * (stop.isEven ? .38 : .62)),
    ];
    final Path way = lavkooWay(<Offset>[
      Offset(x(0), size.height / 2),
      ...places,
      Offset(x(size.width), size.height / 2),
    ]);
    final double shown = size.width * growth.of(0);
    Paint line(double width, double alpha) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = palette.accent.withValues(alpha: alpha);

    canvas
      ..save()
      ..clipRect(isRtl
          ? Rect.fromLTRB(size.width - shown, -20, size.width, size.height + 20)
          : Rect.fromLTRB(0, -20, shown, size.height + 20))
      ..drawPath(way, line(11, .1))
      ..drawPath(way, line(2, 1))
      ..restore();

    for (final (int stop, Offset place) in places.indexed) {
      final double grown = growth.of(stop * 3);
      if (grown == 0) continue;
      canvas
        ..drawCircle(place, 9 * grown, Paint()..color = palette.background)
        ..drawCircle(
            place, 6.5 * grown, line(2, 1)..style = PaintingStyle.stroke);
      if (stop == 0) {
        canvas.drawCircle(
            place, 5.5 * grown, Paint()..color = palette.accentBright);
      }
    }
  }

  @override
  bool shouldRepaint(_Road old) =>
      old.stops != stops || old.palette != palette || old.isRtl != isRtl;
}
