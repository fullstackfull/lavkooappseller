import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_breakdown_model.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// How long the seller has to get this order moving, as sand that runs out along a line.
///
/// The number comes from the marketplace's SLA policy, so it is the same clock
/// the seller is judged by rather than a second, kinder one. It disappears once
/// the order is with the courier — at that point there is nothing left for the
/// seller to be late for, and a countdown would be blaming them for someone
/// else's delay.
class OrderSlaCountdownWidget extends StatelessWidget {
  const OrderSlaCountdownWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final OrderSlaModel? sla =
        context.watch<OrderDetailsController>().breakdown?.sla;
    if (sla?.hoursLeft == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: _TimeLeft(sla: sla!),
    );
  }
}

class _TimeLeft extends StatelessWidget {
  const _TimeLeft({required this.sla});

  final OrderSlaModel sla;

  static const double _soon = 6;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final double hours = sla.hoursLeft!.abs();
    final Color color =
        sla.isLate || hours <= _soon ? palette.warning : palette.text;
    final String deadline = sla.deadline == null
        ? ''
        : DayNames.dayAndHour(context, sla.deadline);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(children: <Widget>[
          Icon(sla.isLate ? Icons.warning_amber_rounded : Icons.hourglass_empty_rounded,
              size: 20, color: color),
          const SizedBox(width: 9),
          Expanded(
            child: Text.rich(
              TextSpan(children: <InlineSpan>[
                if (sla.isLate)
                  TextSpan(
                      text: '${getTranslated('order_is_late_by', context)} '),
                TextSpan(
                    text: _hours(hours),
                    style: LavkooType.figure(22, color: color)),
                TextSpan(
                    text: sla.isLate
                        ? ' ${getTranslated('hours', context)}'
                        : ' ${getTranslated('hours_left_to_process', context)}'),
              ]),
              style: LavkooType.label.copyWith(color: color),
            ),
          ),
        ]),
        const SizedBox(height: 8),
        _Sand(part: _partLeft, color: palette.accent),
        if (deadline.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 7),
            child: Text('${getTranslated('due', context)} $deadline',
                style: LavkooType.small.copyWith(
                    fontWeight: FontWeight.w500, color: palette.secondText)),
          ),
      ],
    );
  }

  /// Of the time the shop was given. All of it has run through once the order is late.
  double get _partLeft => sla.isLate || (sla.windowHours ?? 0) == 0
      ? 0
      : (sla.hoursLeft! / sla.windowHours!).clamp(0, 1);

  /// One decimal under ten hours, none above: "1.5 hours" is useful, "19.4" is
  /// false precision on a window measured in days.
  String _hours(double hours) =>
      hours < 10 ? hours.toStringAsFixed(1) : hours.toStringAsFixed(0);
}

/// What is left of the time lies heaped at the beginning of the line; what has run through is a thread.
class _Sand extends StatelessWidget {
  const _Sand({required this.part, required this.color});

  final double part;
  final Color color;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 1, end: part),
        duration: LavkooMotion.of(context).duration * 2,
        curve: LavkooMotion.travel,
        builder: (BuildContext context, double left, _) => CustomPaint(
          size: const Size(double.infinity, 8),
          painter: _SandPainter(
            left: left,
            color: color,
            isRtl: Directionality.of(context) == TextDirection.rtl,
          ),
        ),
      );
}

class _SandPainter extends CustomPainter {
  const _SandPainter(
      {required this.left, required this.color, required this.isRtl});

  final double left;
  final Color color;
  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    final double y = size.height / 2;
    final double end = size.width * left;
    double x(double along) => isRtl ? size.width - along : along;

    canvas.drawLine(
        Offset(x(0), y),
        Offset(x(size.width), y),
        Paint()
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round
          ..color = color.withValues(alpha: .35));
    if (end < size.height) return;
    canvas.drawLine(
        Offset(x(size.height / 2), y),
        Offset(x(end - size.height / 2), y),
        Paint()
          ..strokeWidth = size.height
          ..strokeCap = StrokeCap.round
          ..color = color);
  }

  @override
  bool shouldRepaint(_SandPainter old) =>
      old.left != left || old.color != color || old.isRtl != isRtl;
}
