import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The way of a basket in this shop: a broken line until it may be ordered, a plain one from there, and
/// a lit one from where it is brought free of charge. It follows what is typed under it.
class OrderRulesWidget extends StatelessWidget {
  const OrderRulesWidget({super.key, required this.marks});

  final List<OrderRule> marks;

  static const double _mark = 46;

  @override
  Widget build(BuildContext context) {
    return LavkooStageWidget(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 18),
      child: CustomPaint(
        painter: _Way(
          reached: <bool>[for (final OrderRule mark in marks) mark.isSet],
          isTurned: Directionality.of(context) == TextDirection.rtl,
          palette: LavkooPalette.dark,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            for (final OrderRule mark in marks)
              Expanded(child: _stop(context, mark)),
          ],
        ),
      ),
    );
  }

  Widget _stop(BuildContext context, OrderRule rule) {
    const LavkooPalette palette = LavkooPalette.dark;
    final bool isLit = rule.isLit && rule.isSet;

    return MergeSemantics(
      child: Column(children: <Widget>[
        Container(
          width: _mark,
          height: _mark,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: isLit ? LavkooLight.lampOf(LavkooLight.sandLamp) : null,
            color: isLit ? null : palette.surfaceAlt,
            border: Border.all(
                color: isLit ? Colors.transparent : palette.strongBorder),
          ),
          child: Icon(rule.icon,
              size: 21, color: isLit ? LavkooLight.onSandLamp : palette.text),
        ),
        const SizedBox(height: 10),
        Text(getTranslated(rule.name, context)!,
            textAlign: TextAlign.center,
            style: LavkooType.note.copyWith(color: palette.secondText)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: rule.isSet
              ? LavkooFigureText(rule.figure!,
                  size: 25,
                  weight: 350,
                  color: palette.text,
                  align: TextAlign.center)
              : Text(getTranslated(rule.otherwise, context)!,
                  textAlign: TextAlign.center,
                  style: LavkooType.words(16, FontWeight.w800, palette.text)),
        ),
      ]),
    );
  }
}

/// One place on the way of a basket.
@immutable
class OrderRule {
  const OrderRule({
    required this.icon,
    required this.name,
    required this.figure,
    required this.otherwise,
    this.isLit = false,
  });

  final IconData icon;

  /// The language key of what is possible from here.
  final String name;

  /// The amount it takes, as finished text; none where it takes nothing or is never granted.
  final String? figure;

  /// The language key of what is said in the place of a [figure].
  final String otherwise;
  final bool isLit;

  bool get isSet => figure != null;
}

/// The line behind the marks.
class _Way extends CustomPainter {
  const _Way(
      {required this.reached, required this.isTurned, required this.palette});

  final List<bool> reached;
  final bool isTurned;
  final LavkooPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    if (isTurned) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    const double height = OrderRulesWidget._mark / 2;
    final double share = size.width / reached.length;
    double at(int mark) => share * (mark + .5);
    final Paint line = Paint()
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..color = palette.accentBright;

    // Before the first amount nothing can be ordered yet.
    final double first = at(0);
    if (reached.first) {
      for (double x = 2; x < first; x += 11) {
        canvas.drawLine(Offset(x, height), Offset(x + 4, height),
            line..color = palette.mutedText);
      }
    } else {
      canvas.drawLine(const Offset(2, height), Offset(first, height), line);
    }
    line.color = palette.accentBright;
    canvas.drawLine(
        Offset(first, height), Offset(size.width - 2, height), line);

    if (reached.length < 2 || !reached.last) return;
    canvas.drawLine(
        Offset(at(reached.length - 1), height),
        Offset(size.width - 2, height),
        line
          ..strokeWidth = 5
          ..shader = ui.Gradient.linear(
              Offset(at(reached.length - 1), height),
              Offset(size.width, height),
              <Color>[LavkooLight.sandLamp.first, LavkooLight.sandLamp.last]));
  }

  @override
  bool shouldRepaint(_Way old) =>
      old.isTurned != isTurned ||
      old.palette != palette ||
      old.reached.toString() != reached.toString();
}
