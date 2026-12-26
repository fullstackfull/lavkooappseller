import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/vat_management/domain/models/vat_report_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';

/// One kind of tax, with each of its rates and what it brought.
class TaxInfoCard extends StatelessWidget {
  final TypeWiseTaxesList taxModel;
  const TaxInfoCard({super.key, required this.taxModel});

  @override
  Widget build(BuildContext context) {
    return LavkooGroupWidget(
      title: taxModel.name ?? '',
      child: Column(children: [
        for (final TaxItem rate in taxModel.data ?? <TaxItem>[])
          LavkooFactWidget(
            name: '${rate.name} (${'${rate.taxRate}'.replaceFirst(RegExp(r'\.0$'), '')}%)',
            value: PriceConverter.convertPrice(context, rate.totalAmount),
          ),
      ]),
    );
  }
}
