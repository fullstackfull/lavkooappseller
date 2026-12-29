import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_price_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_name_widget.dart';
import 'package:syriacosmeticsmanger/data/model/image_full_url.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/file_of_digital_goods_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/number_of.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/served_words.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One line of an order: its photograph with how many of it on the corner, its name and kind, and the
/// price of one. A digital product has its file under it.
class OrderedProductListItemWidget extends StatelessWidget {
  const OrderedProductListItemWidget(
      {super.key, required this.orderDetailsModel, required this.index});

  final OrderDetailsModel orderDetailsModel;

  /// Its place in the order, by which the download that is going on is told.
  final int index;

  bool get _isDigital =>
      orderDetailsModel.productDetails?.productType == 'digital';

  bool get _isMadeAfterTheSale =>
      orderDetailsModel.productDetails?.digitalProductType ==
      'ready_after_sell';

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final ProductDetails? product = orderDetailsModel.productDetails;
    if (product == null) return const SizedBox.shrink();

    final String kind =
        ServedWords.ofKind(orderDetailsModel.variant ?? '', context);
    final int pieces = orderDetailsModel.qty ?? 0;

    return Column(children: <Widget>[
      MergeSemantics(
        child: Row(children: <Widget>[
          _Photo(url: product.thumbnailFullUrl?.path ?? '', pieces: pieces),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                LavkooProductNameWidget(name: product.name, maxLines: 4),
                if (kind.isNotEmpty)
                  Text(kind,
                      style: LavkooType.note
                          .copyWith(height: 1.4, color: palette.secondText)),
                Text(Counted.pieces.inWords(context, pieces),
                    semanticsLabel: '${getTranslated('qty', context)}: $pieces',
                    style: LavkooType.note
                        .copyWith(height: 1.4, color: palette.mutedText)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _PriceOfOne(product: product, price: _price, pieces: pieces),
        ]),
      ),
      if (_isDigital)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: FileOfDigitalGoodsWidget(
            goods: orderDetailsModel,
            index: index,
            isMadeAfterTheSale: _isMadeAfterTheSale,
            onDownload: () => _downloadProduct(context),
          ),
        ),
    ]);
  }

  /// Of the kind that was chosen, where the product has kinds.
  double get _price {
    final ProductDetails product = orderDetailsModel.productDetails!;
    final String? chosen = orderDetailsModel.variant;
    final List<Variation> kinds = product.variation ?? const <Variation>[];

    if (_isDigital && (chosen?.isNotEmpty ?? false)) {
      for (final DigitalVariation kind
          in product.digitalVariation ?? const <DigitalVariation>[]) {
        if (kind.variantKey == chosen) {
          return doubleOf(kind.price) ?? 0;
        }
      }
    }
    if (product.productType == 'physical' && kinds.isNotEmpty) {
      return kinds
              .where((Variation kind) => kind.type == chosen)
              .lastOrNull
              ?.price ??
          0;
    }
    return product.unitPrice?.toDouble() ?? 0;
  }

  void _downloadProduct(BuildContext context) {
    // Read, not interpolated. A file the platform cannot address answers `path: null` beside its 404, and interpolating that
    // null handed the downloader the four letters "null" as a URL (K-17).
    final ImageFullUrl? file = _isMadeAfterTheSale
        ? orderDetailsModel.digitalFileAfterSellFullUrl
        : orderDetailsModel.productDetails?.digitalFileReadyFullUrl;

    String url = file?.path ?? '';

    context.read<OrderDetailsController>().productDownload(
        url: url, fileName: file?.key ?? '', index: index);
  }
}

/// More than one of a thing is easily overlooked while an order is packed: the count lies on the picture.
class _Photo extends StatelessWidget {
  const _Photo({required this.url, required this.pieces});

  final String url;
  final int pieces;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return ExcludeSemantics(
      child: Stack(clipBehavior: Clip.none, children: <Widget>[
        LavkooPhotoWidget.arched(url: url, size: 66),
        if (pieces > 1)
          PositionedDirectional(
            bottom: -5,
            end: -7,
            child: Container(
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              padding: const EdgeInsets.symmetric(horizontal: 7),
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                shape: StadiumBorder(
                    side: BorderSide(color: palette.surface, width: 2)),
                color: palette.badge,
              ),
              child: Text('$pieces',
                  style: LavkooType.words(
                      15, FontWeight.w800, palette.onBadge)),
            ),
          ),
      ]),
    );
  }
}

class _PriceOfOne extends StatelessWidget {
  const _PriceOfOne(
      {required this.product, required this.price, required this.pieces});

  final ProductDetails product;
  final double price;
  final int pieces;

  @override
  Widget build(BuildContext context) {
    final bool isReduced = (product.discount ?? 0) > 0;
    final bool isInTheSale = product.clearanceSale != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        LavkooPriceWidget(
          align: CrossAxisAlignment.end,
          now: PriceConverter.convertPrice(context, price,
              discount: product.discount, discountType: product.discountType),
          before:
              isReduced ? PriceConverter.convertPrice(context, price) : null,
          off: isReduced || isInTheSale
              ? PriceConverter.percentageCalculation(
                  context,
                  product.unitPrice,
                  isInTheSale
                      ? product.clearanceSale?.discountAmount
                      : product.discount,
                  isInTheSale
                      ? product.clearanceSale?.discountType
                      : product.discountType,
                )
              : null,
        ),
        if (pieces > 1)
          Text(getTranslated('each_piece', context)!,
              style: LavkooType.small.copyWith(
                  fontWeight: FontWeight.w500,
                  color: LavkooPalette.of(context).mutedText)),
      ],
    );
  }
}
