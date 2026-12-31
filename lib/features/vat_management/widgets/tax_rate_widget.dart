import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ring_widget.dart';
import 'package:syriacosmeticsmanger/features/vat_management/domain/models/vat_report_model.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One rate of a tax: how much of a hundred it takes, drawn as that part of a circle, and what it brought.
class TaxRateWidget extends StatelessWidget {
  const TaxRateWidget(
      {super.key,
      required this.kind,
      required this.rate,
      required this.amount});

  /// What the tax is taken from, in the words of the server.
  final String? kind;
  final TaxItem rate;
  final double amount;

  /// The server names the tax of an order in English only.
  static String nameOfTheTax(BuildContext context, String? name) =>
      name == 'Order Tax'
          ? getTranslated('order_tax', context) ?? name!
          : name ?? '';

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final double part = rate.taxRate ?? 0;
    final String percent = AmountInWords.percent('$part'.replaceFirst(RegExp(r'\.0$'), ''), language: AmountInWords.languageOf(context));

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(children: <Widget>[
        LavkooRingWidget(
          size: 54,
          part: part / 100,
          isOfConcern: true,
          spoken: percent,
          child: Text(percent,
              textDirection: TextDirection.ltr,
              style: LavkooType.figure(15, weight: 560, color: palette.text)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: LavkooFairLineWidget(
            words: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(rate.name,
                      style: LavkooType.label.copyWith(color: palette.text)),
                  Text(nameOfTheTax(context, kind),
                      style:
                          LavkooType.note.copyWith(color: palette.mutedText)),
                ]),
            figure: LavkooFigureText(
                PriceConverter.convertPrice(context, amount),
                size: 19,
                color: palette.text,
                markColor: palette.accent),
          ),
        ),
      ]),
    );
  }
}
