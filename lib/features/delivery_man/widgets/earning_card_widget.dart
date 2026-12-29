import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_earning_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/rider_money.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One line of a statement of earnings: the order, its hour and what it brought him.
class EarningCardWidget extends StatelessWidget {
  const EarningCardWidget({super.key, required this.earning, this.isWithDay = false});

  final Earning earning;

  /// Whether the line says its day too, where no heading above it does.
  final bool isWithDay;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: LavkooFairLineWidget(
        words: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 3,
          children: <Widget>[
            Text('${getTranslated('order_no', context)} \u2066#${earning.id}\u2069',
                style: LavkooType.label.copyWith(color: palette.text)),
            Text(
                isWithDay
                    ? DayNames.dayAndHour(context, earning.updatedAt)
                    : DayNames.hour(context, earning.updatedAt),
                style: LavkooType.note
                    .copyWith(fontSize: 13, color: palette.mutedText)),
            // What is not delivered yet has not earned him anything for certain.
            if (earning.orderStatus != 'delivered')
              LavkooPillWidget.ofOrder(context,
                  status: earning.orderStatus,
                  text: getTranslated(earning.orderStatus, context) ??
                      earning.orderStatus ??
                      ''),
          ],
        ),
        figure: LavkooFigureText(
            RiderMoney.ofRow(
                context, earning.deliverymanCharge, earning.currencyCode),
            size: 18),
      ),
    );
  }
}
