import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_price_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_state_mark.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_vessel_widget.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_price.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/stock_lasts_widget.dart';
import 'package:syriacosmeticsmanger/features/product_details/controllers/product_details_controller.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/product_gallery_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The product as it stands before its buyers: its pictures in the light, what it costs, the bottle of its stock, and
/// the switch that turns the light over it off and on.
class ProductStageWidget extends StatelessWidget {
  const ProductStageWidget({
    super.key,
    required this.product,
    required this.brand,
    this.travels,
  });

  final Product product;
  final String? brand;
  final Object? travels;

  static const int _approved = 1;

  bool get _isPhysical => product.productType != 'digital';

  @override
  Widget build(BuildContext context) => LavkooStageWidget(
        padding: const EdgeInsets.only(top: 18),
        child: Builder(
          builder: (BuildContext context) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ProductGalleryWidget(
                urls: _pictures,
                travels: travels,
                isLit:
                    product.requestStatus == _approved && product.status != 0,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                child: _facts(context),
              ),
              if (_isPhysical)
                StockLastsWidget(
                    product: product,
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16)),
              if (product.requestStatus == _approved) _light(context),
            ],
          ),
        ),
      );

  /// Every picture once: the small one of the lists is mostly the first of the large ones.
  List<String> get _pictures {
    final List<String> large = <String>[
      for (final picture in product.imagesFullUrl ?? const [])
        if (picture.path?.isNotEmpty ?? false) picture.path!,
    ];
    final String small = product.thumbnailFullUrl?.path ?? '';

    return large.isEmpty ? <String>[small] : large;
  }

  Widget _facts(BuildContext context) {
    final ProductPrice price = ProductPrice.of(context, product);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _state(context),
              const SizedBox(height: 10),
              LavkooProductNameWidget(
                name: product.name,
                brand: brand,
                maxLines: 6,
                style: LavkooType.title,
              ),
              const SizedBox(height: 12),
              LavkooPriceWidget(
                  now: price.now,
                  before: price.before,
                  off: price.off,
                  size: 32),
              if (ProductPrice.discountOf(product).isClearance)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: LavkooPillWidget(
                      text: getTranslated('clearance_sale', context)!,
                      color: LavkooPalette.of(context).accent),
                ),
            ],
          ),
        ),
        if (_isPhysical) ...<Widget>[
          const SizedBox(width: 14),
          _stock(context),
        ],
      ],
    );
  }

  Widget _state(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final (LavkooState mark, String words, Color ink) =
        switch (product.requestStatus) {
      0 => (LavkooState.waiting, 'waits_for_the_platform', palette.warning),
      _approved => (LavkooState.delivered, 'approved', palette.success),
      _ => (LavkooState.gone, 'refused_by_the_platform', palette.error),
    };

    return Row(children: <Widget>[
      LavkooStateMark(mark, size: 18),
      const SizedBox(width: 8),
      Flexible(
        child: Text(getTranslated(words, context)!,
            style: LavkooType.small.copyWith(color: ink)),
      ),
    ]);
  }

  Widget _stock(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int left = product.currentStock ?? 0;
    final int limit = context.select<ShopController?, int>(
        (ShopController? shop) => shop?.shopModel?.reorderLevel ?? 0);
    final LavkooLevel state = LavkooVesselWidget.stateOf(left, limit);

    return Column(children: <Widget>[
      LavkooVesselWidget(
          product: product.id, left: left, limit: limit, height: 86),
      const SizedBox(height: 4),
      if (state == LavkooLevel.gone)
        Text(getTranslated('stock_out', context)!,
            style: LavkooType.label.copyWith(color: palette.error))
      else ...<Widget>[
        LavkooFigureText(left.grouped,
            size: 24,
            color: state == LavkooLevel.low ? palette.warning : palette.text),
        Text(getTranslated('current_stock', context)!,
            style: LavkooType.small.copyWith(color: palette.secondText)),
      ],
    ]);
  }

  Widget _light(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isOn = product.status == 1;

    return DecoratedBox(
      decoration: BoxDecoration(
          color: palette.fill,
          border: Border(top: BorderSide(color: palette.border))),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 14, 12),
        child: LavkooSwitchFieldWidget(
          title: getTranslated('shown_in_the_shop', context)!,
          note: getTranslated(
              isOn ? 'shown_in_the_shop_on' : 'shown_in_the_shop_off', context),
          value: isOn,
          onChanged: (bool value) => _setShown(context, value ? 1 : 0),
        ),
      ),
    );
  }

  Future<void> _setShown(BuildContext context, int status) async {
    final ProductController products = context.read<ProductController>();
    final bool isDone = await context
        .read<ProductDetailsController>()
        .productStatusOnOff(context, product.id, status);
    if (isDone) products.productWasShownOrHidden(product.id, status);
  }
}
