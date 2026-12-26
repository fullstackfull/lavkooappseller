import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_earning_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/rider_money.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// What an order brought him.
class EarningCardWidget extends StatelessWidget {
  final Earning earning;
  final int? index;
  const EarningCardWidget({super.key, required this.earning, this.index});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${getTranslated('order_no', context)} #${earning.id}',
                style: robotoBold.copyWith(fontSize: 15, color: palette.text)),
            Text(DayNames.dayAndHour(context, earning.updatedAt),
                style: robotoRegular.copyWith(fontSize: 13, height: 1.6, color: palette.mutedText)),
          ]),
        ),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(RiderMoney.ofRow(context, earning.deliverymanCharge, earning.currencyCode),
              style: robotoBold.copyWith(fontSize: 16, color: palette.success)),
          const SizedBox(height: 4),
          LavkooPillWidget.ofOrder(context,
              status: earning.orderStatus,
              text: getTranslated(earning.orderStatus, context) ?? earning.orderStatus ?? ''),
        ]),
      ]),
    );
  }
}
