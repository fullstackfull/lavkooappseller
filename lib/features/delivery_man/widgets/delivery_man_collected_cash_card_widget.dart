import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ticket_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/collected_cash_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/rider_money.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One time cash was taken from a delivery man, as the slip that was torn off for it.
class DeliveryManCollectedCashCardWidget extends StatelessWidget {
  const DeliveryManCollectedCashCardWidget(
      {super.key, required this.collectedCash});

  final CollectedCash collectedCash;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final DateTime? day = DayNames.dateOnly(collectedCash.createdAt);

    return LavkooTicketWidget(
      margin: const EdgeInsets.only(bottom: 10),
      stub: 92,
      worth: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
        if (day != null) ...<Widget>[
          Text('${day.day}',
              style: LavkooType.figure(30, color: palette.text)),
          FittedBox(
            child: Text(DayNames.month(context, day).replaceFirst(' ', '\n'),
                textAlign: TextAlign.center,
                style: LavkooType.small.copyWith(color: palette.secondText)),
          ),
        ],
      ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          LavkooFigureText(
              RiderMoney.ofRow(
                  context,
                  double.tryParse('${collectedCash.credit}') ?? 0,
                  collectedCash.currencyCode),
              size: 26),
          const SizedBox(height: 6),
          Text(DayNames.hour(context, collectedCash.createdAt),
              style: LavkooType.note.copyWith(color: palette.secondText)),
          Text('${getTranslated('xid', context)} \u2066#${collectedCash.id}\u2069',
              style: LavkooType.note
                  .copyWith(fontSize: 13, color: palette.mutedText)),
        ],
      ),
    );
  }
}
