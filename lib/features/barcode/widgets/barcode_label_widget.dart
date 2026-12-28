import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// A label as it comes out of the printer: dark ink on white, by day and by night. Its bars hold the number of the
/// product alone, which is what the till looks for.
class BarcodeLabelWidget extends StatelessWidget {
  const BarcodeLabelWidget({super.key, required this.product});

  final Product product;

  static const LavkooPalette _ink = LavkooPalette.light;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: LavkooPalette.of(context).border),
        ),
        child: Column(children: <Widget>[
          Text(AppConstants.companyName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: LavkooType.label.copyWith(color: _ink.text)),
          LavkooNameText(product.name ?? '',
              maxLines: 2,
              style: LavkooType.note
                  .copyWith(height: 1.4, color: _ink.secondText)),
          const SizedBox(height: 3),
          Text(
              PriceConverter.convertPrice(context, product.unitPrice ?? 0,
                  money: product.money),
              style: LavkooType.figure(18, weight: 600, color: _ink.text)),
          const SizedBox(height: 10),
          Directionality(
            textDirection: TextDirection.ltr,
            child: BarcodeWidget(
              height: 62,
              data: product.code!,
              color: _ink.text,
              drawText: false,
              barcode: Barcode.code128(),
            ),
          ),
          const SizedBox(height: 7),
          Text(
              '${getTranslated('code', context)} : \u2066${product.code}\u2069',
              style: LavkooType.note.copyWith(color: _ink.text)),
        ]),
      );
}
