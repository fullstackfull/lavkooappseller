import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_two_in_a_row_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/screens/order_details_screen.dart';
import 'package:syriacosmeticsmanger/features/reports/domain/models/report_models.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One order of the period: what it came to, when and in what state it is, then what was taken off it.
/// It opens the order.
class OrderReportLineWidget extends StatelessWidget {
  final ReportOrderModel order;
  const OrderReportLineWidget({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Map<String, double> takenOff = <String, double>{
      'product_discount': order.productDiscount,
      'coupon_discount': order.couponDiscount,
      'tax': order.tax,
      'commission': order.commission,
    }..removeWhere((_, double amount) => amount <= 0);

    return LavkooPressWidget(
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => OrderDetailsScreen(orderId: order.id))),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              LavkooFairLineWidget(
                words: Text(lavkooApart('#${order.id}'),
                    style: LavkooType.figure(17,
                        weight: 600, color: palette.text)),
                figure: LavkooFigureText(
                    PriceConverter.convertPrice(context, order.orderAmount),
                    size: 21,
                    color: palette.text,
                    markColor: palette.accent),
              ),
              const SizedBox(height: 6),
              LavkooFairLineWidget(
                words: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: LavkooPillWidget.ofOrder(context,
                      status: order.orderStatus,
                      text: getTranslated(order.orderStatus ?? '', context) ??
                          (order.orderStatus ?? '')),
                ),
                figure: Text(DayNames.moment(context, order.createdAt),
                    style: LavkooType.note.copyWith(color: palette.mutedText)),
              ),
              if (takenOff.isNotEmpty) ...<Widget>[
                const SizedBox(height: 10),
                LavkooTwoInARowWidget(gap: 14, below: 6, children: <Widget>[
                  for (final MapEntry<String, double> part in takenOff.entries)
                    _part(context, part.key, part.value),
                ]),
              ],
            ]),
      ),
    );
  }

  Widget _part(BuildContext context, String name, double amount) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(getTranslated(name, context) ?? name,
              style: LavkooType.note.copyWith(color: palette.mutedText)),
          LavkooFigureText(PriceConverter.convertPrice(context, amount),
              size: 15,
              color: palette.secondText,
              markColor: palette.mutedText),
        ]);
  }
}
