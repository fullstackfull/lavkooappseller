import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/features/product_details/screens/product_details_screen.dart';
import 'dart:ui' as ui;


/// A product and how well it sells, as one line of a list: its [rank], what it costs and, in the list of
/// best sellers, how many were sold.
class TopMostProductWidget extends StatelessWidget {
  final Product? productModel;
  final bool isPopular;
  final String? totalSold;
  final int? rank;
  const TopMostProductWidget(
      {super.key,
      this.productModel,
      this.isPopular = false,
      this.totalSold,
      this.rank});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Product product = productModel!;
    final double rating = (product.rating?.isNotEmpty ?? false)
        ? double.parse('${product.rating?[0].average}')
        : 0;
    final bool isOnClearance = (product.clearanceSale?.discountAmount ?? 0) > 0;
    final bool hasDiscount = isOnClearance || (product.discount ?? 0) > 0;

    return LavkooCardWidget(
      corner: LavkooShape.inner,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 14, 10),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => ProductDetailsScreen(productModel: product))),
      child: Row(children: <Widget>[
        if (rank != null)
          SizedBox(
            width: 26,
            child: Text('$rank',
                style: robotoBold.copyWith(
                    fontSize: 18,
                    color: rank! <= 3 ? palette.primary : palette.mutedText)),
          ),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: ColoredBox(
            color: palette.surfaceAlt,
            child: CustomImageWidget(
                image: product.thumbnailFullUrl?.path ?? '',
                width: 60,
                height: 60,
                fit: BoxFit.cover),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(product.name?.trim() ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: robotoMedium.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                        height: 1.35,
                        color: palette.text)),
                const SizedBox(height: 4),
                Wrap(
                    spacing: 8,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                          PriceConverter.convertPrice(
                              context, product.unitPrice,
                              discountType: isOnClearance
                                  ? product.clearanceSale?.discountType
                                  : product.discountType,
                              discount: isOnClearance
                                  ? product.clearanceSale?.discountAmount
                                  : product.discount),
                          style: robotoBold.copyWith(
                              fontSize: Dimensions.fontSizeDefault,
                              color: palette.primary)),
                      if (hasDiscount) ...<Widget>[
                        Text(
                            PriceConverter.convertPrice(
                                context, product.unitPrice),
                            style: robotoRegular.copyWith(
                                fontSize: Dimensions.fontSizeSmall,
                                color: palette.mutedText,
                                decoration: TextDecoration.lineThrough)),
                        Text(
                            isOnClearance
                                ? PriceConverter.percentageCalculation(
                                    context,
                                    product.unitPrice,
                                    product.clearanceSale?.discountAmount,
                                    product.clearanceSale?.discountType)
                                : PriceConverter.percentageCalculation(
                                    context,
                                    product.unitPrice,
                                    product.discount,
                                    product.discountType),
                            textDirection: ui.TextDirection.ltr,
                            style: robotoBold.copyWith(
                                fontSize: Dimensions.fontSizeSmall,
                                color: palette.warning)),
                      ],
                    ]),
                if (rating > 0)
                  Row(children: <Widget>[
                    Icon(Icons.star_rounded, size: 16, color: palette.accent),
                    const SizedBox(width: 4),
                    Text(rating.toStringAsFixed(1),
                        style: robotoMedium.copyWith(
                            fontSize: Dimensions.fontSizeSmall,
                            color: palette.text)),
                    const SizedBox(width: 4),
                    Text(
                        '(${PriceConverter.longToShortPrice(product.reviewsCount?.toDouble() ?? 0, withDecimalPoint: false)})',
                        style: robotoRegular.copyWith(
                            fontSize: Dimensions.fontSizeSmall,
                            color: palette.mutedText)),
                  ]),
              ]),
        ),
        if (!isPopular) ...<Widget>[
          const SizedBox(width: 10),
          Column(children: <Widget>[
            Text(NumberFormat.compact().format(double.parse(totalSold!)),
                style: robotoBold.copyWith(fontSize: 18, color: palette.text)),
            Text(getTranslated('sold', context) ?? '',
                style: robotoRegular.copyWith(
                    fontSize: Dimensions.fontSizeSmall,
                    color: palette.mutedText)),
          ]),
        ],
      ]),
    );
  }
}

class DiscountTagWidget extends StatelessWidget {
  const DiscountTagWidget({
    super.key,
    required this.productModel,
    this.positionedTop = 10,
    this.positionedLeft = 0,
    this.positionedRight = 0,
    this.topLeftBorderRadius = 0,
    this.bottomRightBorderRadius = 0,
  });

  final Product productModel;
  final double positionedTop;
  final double positionedLeft;
  final double positionedRight;
  final double? topLeftBorderRadius;
  final double? bottomRightBorderRadius;

  @override
  Widget build(BuildContext context) {
    final bool isLtr  = Provider.of<LocalizationController>(context, listen: false).isLtr;

    return Positioned(
        top: positionedTop, left: isLtr ? positionedLeft : null, right: !isLtr ? positionedRight : null,
        child: Container(
          transform: Matrix4.translationValues(-1, 0, 0),
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: 3),
          decoration: BoxDecoration(color: Theme.of(context).colorScheme.error,
            borderRadius: BorderRadius.only(
              bottomRight: Radius.circular(isLtr ? Dimensions.paddingSizeSmall : 0),
              topRight: Radius.circular(isLtr ?  Dimensions.paddingSizeSmall : 0),
              bottomLeft: Radius.circular(!isLtr ? Dimensions.paddingSizeSmall : 0),
              topLeft: Radius.circular(!isLtr ? Dimensions.paddingSizeSmall : 0),
            )
          ),
          child: Center(
              child: Directionality(
                textDirection: ui.TextDirection.ltr,
                child: Text(
                  productModel.clearanceSale != null ?
                  PriceConverter.percentageCalculation(context, productModel.unitPrice, productModel.clearanceSale?.discountAmount, productModel.clearanceSale?.discountType) :
                  PriceConverter.percentageCalculation(context, productModel.unitPrice, productModel.discount, productModel.discountType),
                  style: robotoBold.copyWith(color: Theme.of(context).colorScheme.onPrimary, fontSize: Dimensions.fontSizeSmall), textAlign: TextAlign.center,
                ),
              )
          ),
        )
    );
  }
}