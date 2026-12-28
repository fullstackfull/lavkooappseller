import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/shop_figures_controller.dart';
import 'package:syriacosmeticsmanger/features/home/domain/models/shop_figures_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How many days the stock of a product lasts at the pace of this month. Nothing where the sales of the month are not
/// known: the server tells them of the best sellers alone.
class StockLastsWidget extends StatelessWidget {
  const StockLastsWidget(
      {super.key, required this.product, this.padding = EdgeInsets.zero});

  final Product product;
  final EdgeInsets padding;

  static const int _soon = 30;

  /// Further ahead than this the pace of one month tells nothing.
  static const int _foreseen = 90;

  int? _days(BuildContext context) => context
      .select<ShopFiguresController?, BestSeller?>(
          (ShopFiguresController? figures) => figures
              ?.over(FiguresOver.month)
              ?.bestSellers
              ?.where((BestSeller seller) => seller.id == product.id)
              .firstOrNull)
      ?.daysThatLast(product.currentStock);

  @override
  Widget build(BuildContext context) {
    final int days = _days(context) ?? 0;
    if (days == 0 || days > _foreseen) return const SizedBox.shrink();
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: padding,
      child: Text(
        getTranslated('stock_lasts', context)!
            .replaceFirst('{days}', Counted.days.inWords(context, days)),
        style: LavkooType.small.copyWith(
            height: 1.45,
            color: days > _soon ? palette.secondText : palette.warning),
      ),
    );
  }
}
