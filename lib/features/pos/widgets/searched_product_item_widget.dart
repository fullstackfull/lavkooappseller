import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_price_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_row_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/bill_capsule_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/put_on_the_bill.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_price.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// A product that was searched for at the counter. A touch puts it on the bill and leaves what was found where it is.
class SearchedProductItemWidget extends StatelessWidget {
  const SearchedProductItemWidget({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final ProductPrice price = ProductPrice.of(context, product);

    return LavkooProductRowWidget(
      url: product.thumbnailFullUrl?.path ?? '',
      name: product.name,
      figure: price.now,
      underFigure: price.before == null
          ? null
          : LavkooPriceBeforeText(price.before!),
      isFigureUnderTheWords: true,
      warning: product.isSoldOut ? getTranslated('stock_out', context) : null,
      trailing: BillCapsuleWidget(product: product),
      padding: const EdgeInsets.symmetric(vertical: 10),
      onTap: () => putOnTheBill(context, product),
    );
  }
}
