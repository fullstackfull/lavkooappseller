import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_vessel_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/limited_stock_product_update_dialog.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_actions_widget.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/stock_lasts_widget.dart';
import 'package:syriacosmeticsmanger/features/product_details/screens/product_details_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A product that runs out, in a niche of its own: what it looks like, how little is left in its bottle, and the button
/// that puts more of it on the shelf.
class StockOutProductWidget extends StatelessWidget {
  const StockOutProductWidget({super.key, required this.productModel});

  final Product productModel;

  static const double _height = 158;

  void _putMoreThere(BuildContext context) => showLavkooSheet<void>(context,
      (_) => LimitedStockQuantityUpdateDialogWidget(product: productModel));

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Stack(children: <Widget>[
          MergeSemantics(
            child: LavkooPressWidget(
              label: productModel.name,
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) =>
                      ProductDetailsScreen(productModel: productModel))),
              child: _niche(context),
            ),
          ),
          PositionedDirectional(
            top: 0,
            end: 0,
            child: IconButton(
              tooltip: getTranslated('more', context),
              onPressed: () => ProductActionsWidget.open(context, productModel,
                  onStock: () => _putMoreThere(context)),
              icon: Icon(Icons.more_vert_rounded,
                  size: 22, color: palette.mutedText),
            ),
          ),
        ]),
        const SizedBox(height: 10),
        Row(children: <Widget>[
          Expanded(child: _Left(product: productModel)),
          LavkooRoundButtonWidget(
              icon: Icons.add_rounded,
              size: LavkooShape.touch,
              label: getTranslated('update_stock', context)!,
              onTap: () => _putMoreThere(context)),
        ]),
        StockLastsWidget(
            product: productModel, padding: const EdgeInsets.only(top: 4)),
        const SizedBox(height: 6),
        LavkooProductNameWidget(
            name: productModel.name,
            brand: productModel.brand?.name,
            maxLines: 4,
            style: LavkooType.note
                .copyWith(height: 1.42, color: palette.secondText)),
      ],
    );
  }

  Widget _niche(BuildContext context) => LavkooNicheWidget(
        height: _height,
        foot: 22,
        glow: LavkooPalette.of(context).accent,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 8,
          children: <Widget>[
            LavkooPhotoWidget(
                url: productModel.thumbnailFullUrl?.path ?? '',
                width: 66,
                height: 92,
                corners: const BorderRadius.vertical(top: Radius.circular(33))),
            LavkooVesselWidget(
                product: productModel.id,
                left: productModel.currentStock ?? 0,
                limit: _fewIn(context),
                isRunningLow: true,
                height: 104),
          ],
        ),
      );

  static int _fewIn(BuildContext context) =>
      context.select<ShopController?, int>(
          (ShopController? shops) => shops?.shopModel?.reorderLevel ?? 0);
}

class _Left extends StatelessWidget {
  const _Left({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int left = product.currentStock ?? 0;
    if (LavkooVesselWidget.stateOf(left, 0) == LavkooLevel.gone) {
      return Text(getTranslated('stock_gone_one', context)!,
          style: LavkooType.title.copyWith(color: palette.warning));
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: 6,
      children: <Widget>[
        LavkooFigureText(left.grouped, size: 28, color: palette.warning),
        Flexible(
          child: Text(getTranslated('left_in_stock', context)!,
              style: LavkooType.small.copyWith(color: palette.mutedText)),
        ),
      ],
    );
  }
}
