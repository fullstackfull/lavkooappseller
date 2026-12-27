import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figures_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_main_figure_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_night_panel_widget.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The tax of a period and the orders it came from, in one currency.
class VatTotalsWidget extends StatelessWidget {
  final double tax;
  final int orders;
  final double orderAmount;

  const VatTotalsWidget(
      {super.key,
      required this.tax,
      required this.orders,
      required this.orderAmount});

  @override
  Widget build(BuildContext context) {
    return Column(children: <Widget>[
      LavkooNightPanelWidget(
        margin: EdgeInsets.zero,
        child: LavkooMainFigureWidget(
          name: getTranslated('total_vat_amount', context)!,
          value: PriceConverter.convertPrice(context, tax),
        ),
      ),
      const SizedBox(height: 12),
      LavkooFiguresWidget(
          margin: const EdgeInsets.only(bottom: 12),
          figures: <LavkooFigure>[
            LavkooFigure(
                name: getTranslated('total_orders', context)!,
                value: '$orders',
                icon: Icons.receipt_long_outlined),
            LavkooFigure(
              name: getTranslated('total_order_amount', context)!,
              value: PriceConverter.convertPrice(context, orderAmount),
              icon: Icons.payments_outlined,
            ),
          ]),
    ]);
  }
}
