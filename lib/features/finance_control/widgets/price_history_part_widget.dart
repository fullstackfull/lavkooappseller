import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/features/finance_control/domain/models/finance_control_models.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/served_words.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Who changed which price: every change as a step up or down between the price before and the one after,
/// the newest first, with the day over the first of it.
class PriceHistoryPartWidget extends StatelessWidget {
  const PriceHistoryPartWidget({super.key, required this.changes});

  final List<PriceChangeModel> changes;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
      itemCount: changes.length,
      itemBuilder: (BuildContext context, int index) {
        final DateTime? day = DayNames.dateOnly(changes[index].createdAt);
        final bool startsADay = day != null &&
            (index == 0 ||
                day != DayNames.dateOnly(changes[index - 1].createdAt));

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (startsADay) _dayName(context, day, isFirst: index == 0),
            _PriceStep(change: changes[index]),
          ],
        );
      },
    );
  }

  Widget _dayName(BuildContext context, DateTime day, {required bool isFirst}) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: EdgeInsets.only(top: isFirst ? 10 : 28, bottom: 6),
      child: LavkooFairLineWidget(
        words: Semantics(
          header: true,
          child: Text(DayNames.near(context, day),
              style: LavkooType.title.copyWith(color: palette.text)),
        ),
        figure: isFirst
            ? Text(getTranslated('newest_first', context)!,
                style: LavkooType.note.copyWith(color: palette.mutedText))
            : const SizedBox.shrink(),
      ),
    );
  }
}

class _PriceStep extends StatelessWidget {
  const _PriceStep({required this.change});

  final PriceChangeModel change;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet =
        LavkooType.note.copyWith(fontSize: 13, color: palette.mutedText);
    final String? reason = change.reason;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: palette.border))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: <Widget>[
          Row(children: <Widget>[
            Expanded(
              child: change.isFirstPrice
                  // Not a change from nothing: the first price a product was ever given is a different fact.
                  ? Text(getTranslated('first_price', context)!,
                      style:
                          LavkooType.label.copyWith(color: palette.secondText))
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: LavkooFigureText(
                          PriceConverter.convertPrice(
                              context, change.previousPrice ?? 0),
                          size: 17,
                          color: palette.mutedText,
                          markColor: palette.mutedText),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: _step(context),
            ),
            Expanded(
              flex: 2,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: LavkooFigureText(
                    PriceConverter.convertPrice(context, change.newPrice),
                    size: 25,
                    color: palette.text,
                    markColor: palette.accent),
              ),
            ),
          ]),
          LavkooFairLineWidget(
            words: Text(
                getTranslated('price_source_${change.source}', context) ??
                    change.source,
                style: quiet),
            figure:
                Text(DayNames.hour(context, change.createdAt), style: quiet),
          ),
          if (reason?.isNotEmpty ?? false) Text(reason!, style: quiet),
          LavkooFairLineWidget(
            words: Text(ServedWords.ofActor(change.actorName, context) ?? '',
                style: quiet),
            figure: Text(
                '${getTranslated('product', context)} '
                '${lavkooApart('#${change.productId}')}',
                style: quiet),
          ),
        ],
      ),
    );
  }

  /// Up, down, or where the price began.
  Widget _step(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isUp = change.delta > 0;

    return Semantics(
      label: change.isFirstPrice
          ? null
          : getTranslated(isUp ? 'price_went_up' : 'price_went_down', context),
      child: CustomPaint(
        size: const Size(46, 30),
        painter: _StepPainter(
          rise: change.isFirstPrice ? 0 : (isUp ? 1 : -1),
          colour: change.isFirstPrice
              ? palette.mutedText
              : (isUp ? palette.successMark : palette.accent),
          isLeftToRight: Directionality.of(context) == TextDirection.ltr,
        ),
      ),
    );
  }
}

class _StepPainter extends CustomPainter {
  const _StepPainter({
    required this.rise,
    required this.colour,
    required this.isLeftToRight,
  });

  final int rise;
  final Color colour;
  final bool isLeftToRight;

  @override
  void paint(Canvas canvas, Size size) {
    if (!isLeftToRight) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final double middle = size.height / 2;
    final double from = middle + rise * 8;
    final double to = middle - rise * 8;
    canvas
      ..drawPath(
          Path()
            ..moveTo(3, from)
            ..lineTo(size.width / 2 - 5, from)
            ..lineTo(size.width / 2 + 5, to)
            ..lineTo(size.width - 5, to),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..color = colour)
      ..drawCircle(Offset(size.width - 5, to), 4.5, Paint()..color = colour);
  }

  @override
  bool shouldRepaint(_StepPainter old) =>
      old.rise != rise ||
      old.colour != colour ||
      old.isLeftToRight != isLeftToRight;
}
