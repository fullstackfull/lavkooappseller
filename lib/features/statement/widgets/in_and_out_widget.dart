import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What came in and what went out in the lines that are shown, as two bars that leave the same middle,
/// and what is left between them.
class InAndOutWidget extends StatelessWidget {
  const InAndOutWidget({
    super.key,
    required this.entries,
    required this.credits,
    required this.debits,
    required this.net,
    required this.written,
  });

  final int entries;
  final double? credits;
  final double? debits;
  final double? net;
  final String Function(double amount) written;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final double most = math.max(credits?.abs() ?? 0, debits?.abs() ?? 0);
    double part(double? amount) => most == 0 ? 0 : (amount?.abs() ?? 0) / most;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Expanded(
              child: _side(context, 'credited', credits, palette.success,
                  CrossAxisAlignment.start)),
          const SizedBox(width: 12),
          Expanded(
              child: _side(context, 'debited', debits, palette.text,
                  CrossAxisAlignment.end)),
        ]),
        const SizedBox(height: 10),
        ExcludeSemantics(
          child: LavkooGrown(
            data: (credits, debits),
            painted: (LavkooGrowth growth) => _BarsPainter(
              growth: growth,
              cameIn: part(credits),
              wentOut: part(debits),
              light: palette.successMark,
              dark: palette.accent,
              rest: palette.fill,
              isLeftToRight: Directionality.of(context) == TextDirection.ltr,
            ),
            child: const SizedBox(height: 10, width: double.infinity),
          ),
        ),
        const SizedBox(height: 12),
        LavkooFactWidget(
            name: getTranslated('net', context)!,
            value: net == null ? '—' : _signed(net!),
            isStrong: true),
        LavkooFactWidget(
            name: getTranslated('entries', context)!, value: '$entries'),
      ],
    );
  }

  String _signed(double amount) =>
      amount < 0 ? '\u2066${written(amount)}\u2069' : written(amount);

  Widget _side(BuildContext context, String name, double? amount, Color colour,
      CrossAxisAlignment align) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(crossAxisAlignment: align, children: <Widget>[
      Text(getTranslated(name, context)!,
          style: LavkooType.note.copyWith(color: palette.mutedText)),
      LavkooFigureText(amount == null ? '—' : _signed(amount),
          size: 21, color: colour, markColor: palette.mutedText),
    ]);
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter({
    required this.growth,
    required this.cameIn,
    required this.wentOut,
    required this.light,
    required this.dark,
    required this.rest,
    required this.isLeftToRight,
  }) : super(repaint: growth.way);

  final LavkooGrowth growth;
  final double cameIn;
  final double wentOut;
  final Color light;
  final Color dark;
  final Color rest;
  final bool isLeftToRight;

  @override
  void paint(Canvas canvas, Size size) {
    final double half = size.width / 2;
    final Radius round = Radius.circular(size.height / 2);
    void bar(double part, bool isAtStart, Color colour) {
      final double long = (half - 1.5) * part;
      final bool isLeft = isAtStart == isLeftToRight;
      canvas.drawRRect(
          RRect.fromRectAndCorners(
            isLeft
                ? Rect.fromLTWH(half - 1.5 - long, 0, long, size.height)
                : Rect.fromLTWH(half + 1.5, 0, long, size.height),
            topLeft: isLeft ? round : Radius.zero,
            bottomLeft: isLeft ? round : Radius.zero,
            topRight: isLeft ? Radius.zero : round,
            bottomRight: isLeft ? Radius.zero : round,
          ),
          Paint()..color = colour);
    }

    bar(1, true, rest);
    bar(1, false, rest);
    bar(cameIn * growth.of(0), true, light);
    bar(wentOut * growth.of(3), false, dark);
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.cameIn != cameIn || old.wentOut != wentOut || old.rest != rest;
}
