import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_vessel_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_wayside_widget.dart';
import 'package:syriacosmeticsmanger/features/inventory/domain/models/inventory_models.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product_details/screens/product_details_screen.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One time something came in or went out. The bottle beside it is as full as it was afterwards, so that the page read
/// from below shows how the stock came to what it is.
class StockMovementWidget extends StatelessWidget {
  const StockMovementWidget({
    super.key,
    required this.movement,
    required this.isOfOneProduct,
    required this.isLast,
    this.day,
    this.limit,
  });

  final StockMovementModel movement;
  final bool isOfOneProduct;
  final bool isLast;

  /// Over the first one of a day.
  final String? day;
  final int? limit;

  static const double _bottle = 46;

  /// The reasons the shop picks from have words of their own; the reason of a return comes as it was written.
  String? _reason(BuildContext context) {
    if (movement.reason == null) return null;
    final String key = 'reason_${movement.reason}';
    final String told = getTranslated(key, context)!;

    return told == key ? movement.reason : told;
  }

  /// The server names the product of a movement by its number alone. Where the app has read the product before, more of
  /// it is known.
  Product _product(BuildContext context) {
    final ProductController? products = context.read<ProductController?>();

    return <Product>[
      ...?products?.sellerProductModel?.products,
      ...?products?.stockOutProductList,
    ].firstWhere((Product product) => product.id == movement.productId,
        orElse: () => Product(id: movement.productId));
  }

  void _openTheProduct(BuildContext context) => Navigator.push(
      context,
      MaterialPageRoute<void>(
          builder: (_) =>
              ProductDetailsScreen(productModel: _product(context))));

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (day != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(day!,
                  style: LavkooType.label.copyWith(color: palette.accent)),
            ),
          LavkooWaysideWidget(
            markSize: _bottle,
            on: isLast ? LavkooRoadOn.ends : LavkooRoadOn.travelled,
            mark: movement.balanceAfter == null
                ? Icon(
                    movement.isIncrease
                        ? Icons.south_west_rounded
                        : Icons.north_east_rounded,
                    color: palette.secondText)
                : LavkooVesselWidget(
                    product: movement.productId,
                    left: movement.balanceAfter!,
                    limit: limit ?? 0,
                    height: _bottle),
            child: isOfOneProduct || movement.productId == null
                ? _words(context, palette)
                : LavkooPressWidget(
                    label: getTranslated('product_details', context),
                    onTap: () => _openTheProduct(context),
                    child: _words(context, palette,
                        product: _product(context).name ??
                            '${getTranslated('product', context)} ${movement.productId}'),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _words(BuildContext context, LavkooPalette palette,
      {String? product}) {
    final String why = listed(context, <String?>[
      _reason(context),
      if (movement.note?.isNotEmpty ?? false)
        getTranslated(movement.note, context),
      if (movement.createdByType != null)
        getTranslated(movement.createdByType, context),
      if (movement.createdAt != null)
        DayNames.hour(context, movement.createdAt),
    ]);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                  getTranslated('movement_${movement.type}', context) ??
                      movement.type,
                  style: LavkooType.title.copyWith(color: palette.text)),
              if (product != null)
                LavkooNameText(product,
                    maxLines: 2,
                    style: LavkooType.note
                        .copyWith(height: 1.5, color: palette.secondText)),
              if (why.isNotEmpty)
                LavkooNameText(why,
                    style: LavkooType.note
                        .copyWith(height: 1.5, color: palette.mutedText)),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            LavkooFigureText(
                movement.isIncrease
                    ? '+${movement.qtyChange}'
                    : '${movement.qtyChange}',
                size: 26,
                color: movement.isIncrease ? palette.success : palette.text),
            if (movement.balanceAfter != null)
              Text(
                  '${getTranslated('balance_after', context)} ${movement.balanceAfter}',
                  style: LavkooType.note.copyWith(color: palette.mutedText)),
          ],
        ),
      ],
    );
  }
}
