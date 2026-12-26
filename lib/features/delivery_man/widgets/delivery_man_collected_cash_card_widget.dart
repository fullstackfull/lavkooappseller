import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/collected_cash_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/rider_money.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

class DeliveryManCollectedCashCardWidget extends StatelessWidget {
  final CollectedCash collectedCash;
  final int? index;
  const DeliveryManCollectedCashCardWidget({super.key, required this.collectedCash, this.index});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(DayNames.dayAndHour(context, collectedCash.createdAt),
                style: robotoMedium.copyWith(fontSize: 14.5, color: palette.text)),
            Text('${getTranslated('xid', context)} #${collectedCash.id}',
                style: robotoRegular.copyWith(fontSize: 13, height: 1.6, color: palette.mutedText)),
          ]),
        ),
        const SizedBox(width: 12),
        Text(RiderMoney.ofRow(context, double.parse(collectedCash.credit!), collectedCash.currencyCode),
            style: robotoBold.copyWith(fontSize: 16, color: palette.text)),
      ]),
    );
  }
}
