import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/features/vat_management/domain/models/vat_report_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';

/// One kind of tax, with each of its rates and what it brought.
class TaxInfoCard extends StatelessWidget {
  final TypeWiseTaxesList taxModel;
  const TaxInfoCard({super.key, required this.taxModel});

  /// The server names the tax of an order in English only.
  static String nameOfTheTax(BuildContext context, String? name) =>
      name == 'Order Tax' ? getTranslated('order_tax', context) ?? name! : name ?? '';

  String _named(TaxItem rate) => '${rate.name} (${'${rate.taxRate}'.replaceFirst(RegExp(r'\.0$'), '')}%)';

  @override
  Widget build(BuildContext context) {
    return LavkooGroupWidget(
      title: nameOfTheTax(context, taxModel.name),
      child: Column(children: [
        for (final TaxItem rate in taxModel.data ?? <TaxItem>[])
          if (rate.amounts.isEmpty)
            LavkooFactWidget(name: _named(rate), value: PriceConverter.convertPrice(context, rate.totalAmount))
          else
            for (final ({String currencyCode, double amount}) part in rate.amounts)
              AmountsInWidget(
                currencyCode: part.currencyCode,
                child: Builder(builder: (BuildContext context) => LavkooFactWidget(name: _named(rate), value: PriceConverter.convertPrice(context, part.amount))),
              ),
      ]),
    );
  }
}
