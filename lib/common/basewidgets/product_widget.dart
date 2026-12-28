import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_more_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_tab_view_screen.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_actions_widget.dart';
import 'package:syriacosmeticsmanger/helper/product_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/features/product_details/screens/product_details_screen.dart';

/// A product that is running out, on the home tab: what it is, how many are left and what can be done
/// with it.
class ProductWidget extends StatelessWidget {
  final Product productModel;
  const ProductWidget({super.key, required this.productModel});

  static const double _width = 168;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final double rating =
        ProductHelper.getApprovedReviewAverage(productModel.reviews);
    final int stock = productModel.currentStock ?? 0;

    return SizedBox(
      width: _width + 12,
      child: LavkooCardWidget(
        margin: const EdgeInsetsDirectional.only(end: 12),
        padding: EdgeInsets.zero,
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => ProductDetailsScreen(productModel: productModel))),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Stack(children: <Widget>[
                ColoredBox(
                  color: palette.surfaceAlt,
                  child: CustomImageWidget(
                      image: '${productModel.thumbnailFullUrl?.path}',
                      width: _width,
                      height: 128),
                ),
                PositionedDirectional(
                    top: 4, end: 4, child: _Options(product: productModel)),
              ]),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(productModel.name ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: robotoMedium.copyWith(
                              fontSize: Dimensions.fontSizeDefault,
                              height: 1.35,
                              color: palette.text)),
                      const SizedBox(height: 6),
                      Text('${getTranslated('stock', context) ?? ''}: $stock',
                          style: robotoBold.copyWith(
                              fontSize: Dimensions.fontSizeSmall,
                              color:
                                  stock == 0 ? palette.error : palette.warning)),
                      const SizedBox(height: 4),
                      Row(children: <Widget>[
                        Icon(Icons.star_rounded, size: 16, color: palette.accent),
                        const SizedBox(width: 4),
                        Text(rating.toStringAsFixed(1),
                            style: robotoMedium.copyWith(
                                fontSize: Dimensions.fontSizeSmall,
                                color: palette.text)),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                              '(${productModel.reviewsCount ?? 0} ${getTranslated('reviews', context) ?? ''})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: robotoRegular.copyWith(
                                  fontSize: Dimensions.fontSizeSmall,
                                  color: palette.mutedText)),
                        ),
                      ]),
                    ]),
              ),
            ]),
      ),
    );
  }
}


class _Options extends StatelessWidget {
  const _Options({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooMoreWidget(
      dots: DecoratedBox(
        decoration: BoxDecoration(
            color: palette.surface.withValues(alpha: .92),
            shape: BoxShape.circle),
        child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(Icons.more_horiz_rounded,
                size: 20, color: palette.text)),
      ),
      actions: <LavkooAction>[
        LavkooAction(
          icon: Icons.edit_outlined,
          name: getTranslated('edit', context)!,
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) =>
                  AddProductTabView(product: product, fromHome: false))),
        ),
        LavkooAction(
          icon: Icons.delete_outline_rounded,
          name: getTranslated('delete', context)!,
          isDanger: true,
          onTap: () => ProductActionsWidget.delete(product),
        ),
      ],
    );
  }
}
