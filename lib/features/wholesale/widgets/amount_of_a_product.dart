import 'package:flutter/widgets.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/features/wholesale/domain/models/wholesale_models.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';

/// [amount] in the money [product] is priced in, whichever market the app works in.
String amountOfAProduct(
        BuildContext context, WholesaleProduct product, double amount) =>
    lavkooTogether(
        '${PriceConverter.amountOfCurrency(context, amount, product.currency)} ${product.currency}');
