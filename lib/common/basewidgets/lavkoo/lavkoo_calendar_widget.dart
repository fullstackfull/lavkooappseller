import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_wheel_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The days of a month, one of them chosen or a span of them. The span is a ribbon of light that runs
/// through the weeks from its first day to its last. A touch on the name of the month turns to another
/// month and year.
class LavkooCalendarWidget extends StatefulWidget {
  const LavkooCalendarWidget({
    super.key,
    required this.first,
    required this.last,
    required this.onChosen,
    this.from,
    this.to,
    this.isSpan = false,
  });

  /// Between these two a day can be chosen.
  final DateTime first;
  final DateTime last;

  final DateTime? from;

  /// The last day of a span, once it is chosen.
  final DateTime? to;
  final bool isSpan;

  /// The first day, and the last one of a span as soon as there is one.
  final void Function(DateTime from, DateTime? to) onChosen;

  @override
  State<LavkooCalendarWidget> createState() => _LavkooCalendarWidgetState();
}

class _LavkooCalendarWidgetState extends State<LavkooCalendarWidget>
    with SingleTickerProviderStateMixin {
  static const int _weeks = 6;
  static const double _week = 46;

  late DateTime _month = _monthOf(widget.to ?? widget.from ?? _today);
  late final AnimationController _reach =
      AnimationController.unbounded(vsync: this, value: _length);
  bool _isTurning = false;
  bool _isGoingOn = true;

  DateTime get _today {
    final DateTime now = DateUtils.dateOnly(DateTime.now());
    if (now.isBefore(widget.first)) return widget.first;
    return now.isAfter(widget.last) ? widget.last : now;
  }

  double get _length => widget.from == null || widget.to == null
      ? 0
      : DayNames.daysBetween(widget.from!, widget.to!).toDouble();

  static DateTime _monthOf(DateTime day) => DateTime(day.year, day.month);

  @override
  void didUpdateWidget(LavkooCalendarWidget old) {
    super.didUpdateWidget(old);
    if (old.from == widget.from && old.to == widget.to) return;

    final DateTime? seen = widget.to ?? widget.from;
    if (seen != null) _month = _monthOf(seen);
    if (old.from != widget.from) _reach.value = 0;
    if (LavkooMotion.isReducedByDevice(context)) {
      _reach.value = _length;
    } else {
      _reach.follow(_length, LavkooMotion.following(14));
    }
  }

  @override
  void dispose() {
    _reach.dispose();
    super.dispose();
  }

  bool _canBeChosen(DateTime day) =>
      DayNames.daysBetween(widget.first, day) >= 0 &&
      DayNames.daysBetween(day, widget.last) >= 0;

  void _choose(DateTime day) {
    LavkooHaptics.selection();
    final DateTime? from = widget.from;
    final bool endsHere = widget.isSpan &&
        from != null &&
        widget.to == null &&
        !day.isBefore(from);
    endsHere ? widget.onChosen(from, day) : widget.onChosen(day, null);
  }

  bool _hasMonth(int step) {
    final DateTime month = DateTime(_month.year, _month.month + step);
    return !month.isBefore(_monthOf(widget.first)) &&
        !month.isAfter(_monthOf(widget.last));
  }

  void _go(int step) {
    if (!_hasMonth(step)) return;
    setState(() {
      _isGoingOn = step > 0;
      _month = DateTime(_month.year, _month.month + step);
    });
  }

  void _turnTo(int year, int month) {
    DateTime turned = DateTime(year, month);
    if (turned.isBefore(_monthOf(widget.first))) {
      turned = _monthOf(widget.first);
    }
    if (turned.isAfter(_monthOf(widget.last))) turned = _monthOf(widget.last);
    setState(() => _month = turned);
  }

  void _swipe(DragEndDetails finger) {
    final double speed = finger.primaryVelocity ?? 0;
    if (speed.abs() < 200) return;
    final bool isTowardsTheEnd =
        (speed < 0) == (Directionality.of(context) == TextDirection.ltr);
    _go(isTowardsTheEnd ? 1 : -1);
  }

  @override
  Widget build(BuildContext context) {
    final bool isStill = LavkooMotion.isReducedByDevice(context);

    return Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      _head(context),
      const SizedBox(height: 6),
      SizedBox(
        height: 30 + _weeks * _week,
        child: AnimatedSwitcher(
          duration: isStill ? Duration.zero : LavkooMotion.elegant.duration,
          switchInCurve: LavkooMotion.travel,
          switchOutCurve: Curves.easeOut,
          transitionBuilder: _passing,
          child: _isTurning
              ? _wheels(context)
              : GestureDetector(
                  key: ValueKey<DateTime>(_month),
                  onHorizontalDragEnd: _swipe,
                  excludeFromSemantics: true,
                  child: _days(context),
                ),
        ),
      ),
    ]);
  }

  /// A month comes in from the side it lies on; only the new one moves.
  Widget _passing(Widget child, Animation<double> way) {
    final bool isComing = child.key == ValueKey<DateTime>(_month);
    final double side =
        (Directionality.of(context) == TextDirection.ltr) == _isGoingOn
            ? .12
            : -.12;

    return FadeTransition(
      opacity: way,
      child: isComing
          ? SlideTransition(
              position: Tween<Offset>(begin: Offset(side, 0), end: Offset.zero)
                  .animate(way),
              child: child)
          : child,
    );
  }

  Widget _head(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(children: <Widget>[
      Expanded(
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: LavkooPressWidget(
            onTap: () => setState(() => _isTurning = !_isTurning),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: LavkooShape.touch),
              child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
                Flexible(
                  child: Text(
                    DateFormat('MMMM yyyy',
                            Localizations.localeOf(context).languageCode)
                        .format(_month),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: LavkooType.title.copyWith(color: palette.text),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                    _isTurning
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    size: 20,
                    color: palette.accent),
              ]),
            ),
          ),
        ),
      ),
      if (!_isTurning)
        for (final (int step, String name, IconData arrow)
            in const <(int, String, IconData)>[
          (-1, 'month_before', Icons.chevron_left_rounded),
          (1, 'month_after', Icons.chevron_right_rounded),
        ])
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 8),
            child: LavkooRoundButtonWidget(
              icon: arrow,
              label: getTranslated(name, context)!,
              size: LavkooShape.touch,
              onTap: _hasMonth(step) ? () => _go(step) : null,
            ),
          ),
    ]);
  }

  Widget _wheels(BuildContext context) {
    final DateFormat month =
        DateFormat('MMMM', Localizations.localeOf(context).languageCode);
    final int years = widget.last.year - widget.first.year + 1;

    return Row(
      key: const ValueKey<String>('months and years'),
      spacing: 10,
      children: <Widget>[
        Expanded(
          flex: 3,
          child: LavkooWheelWidget(
            label: getTranslated('month', context)!,
            isOfWords: true,
            values: <String>[
              for (int number = 1; number <= 12; number++)
                month.format(DateTime(2024, number)),
            ],
            chosen: _month.month - 1,
            onChosen: (int place) => _turnTo(_month.year, place + 1),
          ),
        ),
        Expanded(
          flex: 2,
          child: LavkooWheelWidget(
            label: getTranslated('year', context)!,
            values: <String>[
              for (int place = 0; place < years; place++)
                '${widget.first.year + place}',
            ],
            chosen: _month.year - widget.first.year,
            onChosen: (int place) =>
                _turnTo(widget.first.year + place, _month.month),
          ),
        ),
      ],
    );
  }

  Widget _days(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int firstOfWeek =
        MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final int before = (_month.weekday - firstOfWeek) % 7;
    final int days = DateUtils.getDaysInMonth(_month.year, _month.month);
    final DateFormat initial =
        DateFormat('EEEEE', Localizations.localeOf(context).languageCode);

    return Column(children: <Widget>[
      ExcludeSemantics(
        child: SizedBox(
          height: 30,
          child: Row(children: <Widget>[
            for (int day = 0; day < 7; day++)
              Expanded(
                child: Text(
                  // The seventh of January 2024 was a Sunday, the day the week is counted from here.
                  initial.format(DateTime(2024, 1, 7 + firstOfWeek + day)),
                  textAlign: TextAlign.center,
                  style: LavkooType.small.copyWith(color: palette.mutedText),
                ),
              ),
          ]),
        ),
      ),
      SizedBox(
        height: _weeks * _week,
        child: CustomPaint(
          painter: _Ribbon(
            before: before,
            days: days,
            from: widget.from == null
                ? null
                : DayNames.daysBetween(_month, widget.from!),
            reach: _reach,
            light: LavkooLight.of(context),
            ribbon: palette.accent.withValues(alpha: .2),
            isRtl: Directionality.of(context) == TextDirection.rtl,
          ),
          child: Column(children: <Widget>[
            for (int week = 0; week < _weeks; week++)
              Expanded(
                child: Row(children: <Widget>[
                  for (int day = 0; day < 7; day++)
                    Expanded(
                      child: _day(context, week * 7 + day - before + 1, days),
                    ),
                ]),
              ),
          ]),
        ),
      ),
    ]);
  }

  Widget _day(BuildContext context, int number, int days) {
    if (number < 1 || number > days) return const SizedBox.shrink();

    final LavkooPalette palette = LavkooPalette.of(context);
    final DateTime day = DateTime(_month.year, _month.month, number);
    final bool isLit = DateUtils.isSameDay(day, widget.from) ||
        DateUtils.isSameDay(day, widget.to);
    final bool isOpen = _canBeChosen(day);
    final bool isToday = DateUtils.isSameDay(day, DateTime.now());

    return Semantics(
      button: true,
      enabled: isOpen,
      selected: isLit,
      excludeSemantics: true,
      label: DayNames.named(context, day),
      onTap: isOpen ? () => _choose(day) : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: isOpen ? () => _choose(day) : null,
        child: Stack(alignment: Alignment.center, children: <Widget>[
          Text(
            '$number',
            textScaler:
                MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4),
            style: LavkooType.figure(17,
                weight: isLit || isToday ? 600 : 400,
                color: isLit
                    ? LavkooLight.of(context).onLamp
                    : isOpen
                        ? palette.text
                        : palette.mutedText.withValues(alpha: .5)),
          ),
          if (isToday && !isLit)
            Align(
              alignment: const Alignment(0, .78),
              child: Container(
                width: 14,
                height: 2.5,
                decoration: BoxDecoration(
                    color: palette.accent,
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
        ]),
      ),
    );
  }
}

/// The light under the chosen days: a lamp on the first and one on the last, a ribbon between them
/// that runs out at the end of a week and comes in again at the beginning of the next.
class _Ribbon extends CustomPainter {
  _Ribbon({
    required this.before,
    required this.days,
    required this.from,
    required this.reach,
    required this.light,
    required this.ribbon,
    required this.isRtl,
  }) : super(repaint: reach);

  /// The empty places before the first day of the month, and how many days it has.
  final int before;
  final int days;

  /// The first chosen day counted from the first of the month, below nothing where it lies in an
  /// earlier one.
  final int? from;

  /// How many days the ribbon goes on after it.
  final Animation<double> reach;
  final LavkooLight light;
  final Color ribbon;
  final bool isRtl;

  static const double _lamp = 20;

  @override
  void paint(Canvas canvas, Size size) {
    if (from == null) return;
    final double column = size.width / 7;
    final double row = size.height / _LavkooCalendarWidgetState._weeks;
    final double begins = from!.toDouble();
    final double ends = begins + reach.value;

    double across(double place, int week) =>
        (place + before - week * 7 + .5) * column;
    double mirrored(double x) => isRtl ? size.width - x : x;

    if (reach.value > .05) {
      for (int week = 0; week < _LavkooCalendarWidgetState._weeks; week++) {
        final double opens = math.max(week * 7 - before, 0).toDouble();
        final double closes =
            math.min(week * 7 - before + 6, days - 1).toDouble();
        final double a = math.max(begins, opens);
        final double b = math.min(ends, closes);
        if (b < a) continue;

        final bool isFirst = begins >= opens;
        final bool isLast = ends <= closes;
        final double near = across(a, week) - (isFirst ? _lamp : column / 2);
        final double far = across(b, week) + (isLast ? _lamp : column / 2);
        final double middle = (week + .5) * row;
        final Radius roundAtTheBeginning = Radius.circular(isFirst ? _lamp : 5);
        final Radius roundAtTheEnd = Radius.circular(isLast ? _lamp : 5);
        canvas.drawRRect(
          RRect.fromLTRBAndCorners(
            math.min(mirrored(near), mirrored(far)),
            middle - _lamp,
            math.max(mirrored(near), mirrored(far)),
            middle + _lamp,
            topLeft: isRtl ? roundAtTheEnd : roundAtTheBeginning,
            bottomLeft: isRtl ? roundAtTheEnd : roundAtTheBeginning,
            topRight: isRtl ? roundAtTheBeginning : roundAtTheEnd,
            bottomRight: isRtl ? roundAtTheBeginning : roundAtTheEnd,
          ),
          Paint()..color = ribbon,
        );
      }
    }

    for (final double place in <double>{begins, ends}) {
      final int day = place.round();
      if (day < 0 || day >= days) continue;
      final int week = (day + before) ~/ 7;
      final Offset middle =
          Offset(mirrored(across(place, week)), (week + .5) * row);
      final Rect lamp = Rect.fromCircle(center: middle, radius: _lamp);
      canvas.drawCircle(middle, _lamp,
          Paint()..shader = light.lampGradient.createShader(lamp));
    }
  }

  @override
  bool shouldRepaint(_Ribbon old) =>
      old.before != before ||
      old.days != days ||
      old.from != from ||
      old.light != light ||
      old.ribbon != ribbon ||
      old.isRtl != isRtl;
}
