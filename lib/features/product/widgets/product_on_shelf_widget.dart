import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_price_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_state_mark.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_swipe_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_vessel_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_actions_widget.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_price.dart';
import 'package:syriacosmeticsmanger/features/product_details/screens/product_details_screen.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_page_transitions.dart';

/// One product as it stands in the shop: its picture and the bottle of its stock stand on a board, and from the edge of
/// the board hangs what it costs. The light is out over a product that buyers do not see.
class ProductOnShelfWidget extends StatelessWidget {
  const ProductOnShelfWidget({super.key, required this.product, this.onChosen});

  final Product product;

  /// Where it is to be chosen: it is then neither opened nor changed from here.
  final ValueChanged<Product>? onChosen;

  /// By this name the page remembers that its rows have been swiped both ways.
  static const String list = 'products';

  static const double _vesselRoom = 62;

  bool get _isShown => product.status != 0;

  Object get _travels => (list, product.id);

  void _open(BuildContext context) {
    LavkooHaptics.light();
    LavkooOpening.touched(context);
    Navigator.push(
        context,
        MaterialPageRoute<void>(
            builder: (_) => ProductDetailsScreen(
                productModel: product, travels: _travels)));
  }

  @override
  Widget build(BuildContext context) {
    if (onChosen case final ValueChanged<Product> choose) {
      return _row(context, onTap: (_) => choose(product));
    }

    return LavkooSwipeRowWidget(
      list: list,
      corner: 0,
      towardsEnd: LavkooSwipeAct(
          icon: Icons.edit_rounded,
          label: getTranslated('edit', context)!,
          onDone: () => ProductActionsWidget.edit(product)),
      towardsStart: LavkooSwipeAct(
          icon: Icons.delete_outline_rounded,
          label: getTranslated('delete', context)!,
          isForward: false,
          onDone: () => ProductActionsWidget.delete(product)),
      child: _row(context, onTap: _open),
    );
  }

  Widget _row(BuildContext context,
          {required void Function(BuildContext row) onTap}) =>
      Material(
        color: LavkooPalette.of(context).background,
        child: Builder(
          builder: (BuildContext row) => InkWell(
            highlightColor: Colors.transparent,
            onTap: () => onTap(row),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[_onTheBoard(context), _edge(context)],
            ),
          ),
        ),
      );

  Widget _onTheBoard(BuildContext context) => Stack(children: <Widget>[
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 16, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Opacity(
                opacity: _isShown ? 1 : .42,
                child: LavkooPhotoWidget(
                  url: product.thumbnailFullUrl?.path ?? '',
                  width: 92,
                  height: 112,
                  corners:
                      const BorderRadius.vertical(top: Radius.circular(46)),
                  travels: _travels,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _words(context),
                ),
              ),
              SizedBox(
                width: _vesselRoom,
                child: product.productType == 'digital'
                    ? const _Digital()
                    : _Vessel(product: product),
              ),
            ],
          ),
        ),
        if (onChosen == null)
          PositionedDirectional(
            top: 6,
            end: 6,
            child: IconButton(
              tooltip: getTranslated('more', context),
              onPressed: () => ProductActionsWidget.open(context, product),
              icon: Icon(Icons.more_vert_rounded,
                  size: 22, color: LavkooPalette.of(context).mutedText),
            ),
          ),
      ]);

  Widget _words(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int choices = (product.variation?.length ?? 0) +
        (product.digitalVariation?.length ?? 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        LavkooProductNameWidget(
            name: product.name,
            brand: product.brand?.name,
            maxLines: 5,
            style: LavkooType.label.copyWith(
                height: 1.42,
                color: _isShown ? palette.text : palette.secondText)),
        if (choices > 0)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(Counted.choices.inWords(context, choices),
                style: LavkooType.small.copyWith(
                    fontWeight: FontWeight.w500, color: palette.mutedText)),
          ),
        if (_notInTheShop(palette)
            case (final Widget mark, final String why, final Color ink))
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(children: <Widget>[
              mark,
              const SizedBox(width: 6),
              Flexible(
                child: Text(getTranslated(why, context)!,
                    style: LavkooType.small.copyWith(color: ink)),
              ),
            ]),
          ),
      ],
    );
  }

  /// Why buyers do not find it or still see it as it was, or nothing when neither is so.
  (Widget, String, Color)? _notInTheShop(LavkooPalette palette) =>
      switch (product.requestStatus) {
        0 => (
            const LavkooStateMark(LavkooState.waiting),
            'waits_for_the_platform',
            palette.warning
          ),
        null || 1 when product.waitingChange != null => (
            LavkooStateMark(product.waitingChange!.isWaiting
                ? LavkooState.waiting
                : LavkooState.gone),
            product.waitingChange!.isWaiting
                ? 'change_waits_for_the_platform'
                : 'change_was_refused',
            product.waitingChange!.isWaiting ? palette.warning : palette.error
          ),
        null || 1 => _isShown
            ? null
            : (
                Icon(Icons.visibility_off_outlined,
                    size: 17, color: palette.mutedText),
                'hidden_from_buyers',
                palette.mutedText
              ),
        _ => (
            const LavkooStateMark(LavkooState.gone),
            'refused_by_the_platform',
            palette.error
          ),
      };

  /// The edge of the board, with the price on it.
  Widget _edge(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final ProductPrice price = ProductPrice.of(context, product);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(
            top: BorderSide(color: palette.strongBorder, width: 1.5),
            bottom: BorderSide(color: palette.border)),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 9, 16, 10),
        child: Row(children: <Widget>[
          Expanded(
            child: LavkooPriceWidget(
                now: price.now,
                before: price.before,
                off: price.off,
                isInLine: true),
          ),
          const SizedBox(width: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: _vesselRoom),
            child: product.productType == 'digital'
                ? Text(getTranslated('digital', context)!,
                    textAlign: TextAlign.center,
                    style: LavkooType.small.copyWith(color: palette.mutedText))
                : _Left(product: product),
          ),
        ]),
      ),
    );
  }
}

/// How many pieces the shop calls few; zero where it has not said so, or where the shop is not known here.
int _fewOf(BuildContext context) => context.select<ShopController?, int>(
    (ShopController? shops) => shops?.shopModel?.reorderLevel ?? 0);

class _Vessel extends StatelessWidget {
  const _Vessel({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) => Center(
        child: LavkooVesselWidget(
            product: product.id,
            left: product.currentStock ?? 0,
            limit: _fewOf(context),
            height: 66),
      );
}

/// What is sold as a file has no bottle.
class _Digital extends StatelessWidget {
  const _Digital();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Icon(Icons.file_download_outlined,
            size: 28, color: LavkooPalette.of(context).mutedText),
      );
}

/// How many pieces are left, under the bottle that shows it.
class _Left extends StatelessWidget {
  const _Left({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int left = product.currentStock ?? 0;
    final Color ink =
        switch (LavkooVesselWidget.stateOf(left, _fewOf(context))) {
      LavkooLevel.plenty => palette.text,
      LavkooLevel.low || LavkooLevel.gone => palette.warning,
    };

    return Semantics(
      label: '$left ${getTranslated('in_stock', context)}',
      excludeSemantics: true,
      child: left > 0
          ? LavkooFigureText(left.grouped,
              size: 17, weight: 450, align: TextAlign.center, color: ink)
          : Text(getTranslated('stock_out', context)!,
              textAlign: TextAlign.center,
              style: LavkooType.small.copyWith(color: ink)),
    );
  }
}
