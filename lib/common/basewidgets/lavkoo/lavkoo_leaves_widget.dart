import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_texture.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The two days a time lies between, as two leaves of a calendar with a thread from one to the other. A
/// leaf without a day is still to be torn off; pressed, a leaf asks for its day.
class LavkooLeavesWidget extends StatelessWidget {
  const LavkooLeavesWidget({
    super.key,
    required this.from,
    required this.to,
    required this.onFrom,
    required this.onTo,
    this.fromName,
    this.toName,
    this.fromFault,
    this.toFault,
    this.isWithHour = false,
  });

  final DateTime? from;
  final DateTime? to;
  final VoidCallback? onFrom;
  final VoidCallback? onTo;

  /// What the two days are called; "start date" and "end date" where nothing is said.
  final String? fromName;
  final String? toName;

  /// What is wrong with a day, under its leaf.
  final String? fromFault;
  final String? toFault;

  /// Whether the hour of a day counts too and is written on its leaf.
  final bool isWithHour;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
            child: _Leaf(
                name: fromName ?? getTranslated('start_date', context)!,
                day: from,
                fault: fromFault,
                isWithHour: isWithHour,
                onTap: onFrom)),
        const Padding(
          padding: EdgeInsets.only(top: 92),
          child: _Thread(),
        ),
        Expanded(
            child: _Leaf(
                name: toName ?? getTranslated('end_date', context)!,
                day: to,
                fault: toFault,
                isWithHour: isWithHour,
                onTap: onTo)),
      ],
    );
  }
}

class _Leaf extends StatelessWidget {
  const _Leaf(
      {required this.name,
      required this.day,
      required this.fault,
      required this.isWithHour,
      required this.onTap});

  final String name;
  final DateTime? day;
  final String? fault;
  final bool isWithHour;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(name, style: LavkooType.label.copyWith(color: palette.text)),
          const SizedBox(height: 8),
          Semantics(
            button: onTap != null,
            child: LavkooPressWidget(
              onTap: onTap,
              child: CustomPaint(
                foregroundPainter: _Binding(palette.strongBorder),
                child: Container(
                  height: 142,
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 7),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                        color:
                            fault == null ? palette.border : palette.errorMark,
                        width: fault == null ? 1 : 1.5),
                  ),
                  child: AnimatedSwitcher(
                    duration: LavkooMotion.of(context).duration,
                    transitionBuilder: _torn,
                    child: day == null
                        ? const _Open(key: ValueKey<String>('open'))
                        : _Day(
                            key: ValueKey<DateTime>(day!),
                            day: day!,
                            isWithHour: isWithHour),
                  ),
                ),
              ),
            ),
          ),
          if (fault != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(fault!,
                  style: LavkooType.note.copyWith(color: palette.error)),
            ),
        ],
      ),
    );
  }

  /// The new leaf falls into its place from the binding.
  static Widget _torn(Widget child, Animation<double> way) {
    return AnimatedBuilder(
      animation: way,
      child: child,
      builder: (BuildContext context, Widget? child) => Transform(
        alignment: Alignment.topCenter,
        transform: Matrix4.identity()
          ..setEntry(3, 2, .0016)
          ..rotateX((1 - way.value) * math.pi / 2.2),
        child: Opacity(opacity: way.value, child: child),
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({super.key, required this.day, required this.isWithHour});

  final DateTime day;
  final bool isWithHour;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(children: <Widget>[
      Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(8, 13, 8, 7),
        color: palette.fill,
        child: Text(DayNames.month(context, day),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: LavkooType.note
                .copyWith(color: palette.secondText, height: 1.3)),
      ),
      Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text('${day.day}',
                style: LavkooType.figure(46, color: palette.text, weight: 280)
                    .copyWith(height: 1.05)),
            Text(
                isWithHour
                    ? DayNames.hour(context, day)
                    : DayNames.weekday(context, day),
                style: LavkooType.note.copyWith(color: palette.mutedText)),
          ],
        ),
      ),
    ]);
  }
}

class _Open extends StatelessWidget {
  const _Open({super.key});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return CustomPaint(
      painter: _Untorn(palette.border),
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
          Icon(Icons.calendar_month_rounded, size: 26, color: palette.accent),
          const SizedBox(height: 8),
          Text(getTranslated('select_date', context)!,
              textAlign: TextAlign.center,
              style: LavkooType.label.copyWith(color: palette.secondText)),
        ]),
      ),
    );
  }
}

class _Untorn extends CustomPainter {
  const _Untorn(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      canvas.drawRect(Offset.zero & size, LavkooTexture.hatch(color, line: 1));

  @override
  bool shouldRepaint(_Untorn old) => old.color != color;
}

/// The two rings that hold a leaf.
class _Binding extends CustomPainter {
  const _Binding(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color;
    for (final double at in <double>[.28, .72]) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(
                  center: Offset(size.width * at, 8), width: 5, height: 16),
              const Radius.circular(3)),
          paint);
    }
  }

  @override
  bool shouldRepaint(_Binding old) => old.color != color;
}

/// The time between the two days, not yet gone.
class _Thread extends StatelessWidget {
  const _Thread();

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 26,
        height: 8,
        child: CustomPaint(
            painter: _ThreadPainter(LavkooPalette.of(context).accent)),
      );
}

class _ThreadPainter extends CustomPainter {
  const _ThreadPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color;
    for (int dot = 0; dot < 3; dot++) {
      canvas.drawCircle(
          Offset(size.width / 2 + (dot - 1) * 7, size.height / 2), 1.7, paint);
    }
  }

  @override
  bool shouldRepaint(_ThreadPainter old) => old.color != color;
}
