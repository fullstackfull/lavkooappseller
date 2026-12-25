import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/confirmation_dialog_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_tab_view_screen.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/filter_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/product_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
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

enum _Option { edit, delete }

class _Options extends StatelessWidget {
  const _Options({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    PopupMenuItem<_Option> option(
            _Option value, IconData icon, String word, Color color) =>
        PopupMenuItem<_Option>(
          value: value,
          child: Row(children: <Widget>[
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 12),
            Text(getTranslated(word, context) ?? word,
                style: robotoMedium.copyWith(color: color)),
          ]),
        );

    return PopupMenuButton<_Option>(
      tooltip: getTranslated('options', context),
      icon: DecoratedBox(
        decoration: BoxDecoration(
            color: palette.surface.withValues(alpha: .92),
            shape: BoxShape.circle),
        child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(Icons.more_horiz_rounded,
                size: 20, color: palette.text)),
      ),
      onSelected: (_Option option) => switch (option) {
        _Option.edit => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) =>
                AddProductTabView(product: product, fromHome: false))),
        _Option.delete => _askToDelete(context),
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<_Option>>[
        option(_Option.edit, Icons.edit_outlined, 'edit', palette.text),
        option(_Option.delete, Icons.delete_outline_rounded, 'delete',
            palette.error),
      ],
    );
  }

  void _askToDelete(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => ConfirmationDialogWidget(
        icon: Images.deleteProduct,
        refund: false,
        description:
            getTranslated('are_you_sure_want_to_delete_this_product', context),
        onYesPressed: () {
                                Provider.of<ProductController>(context, listen: false)
                                    .deleteProduct(context, product.id)
                                    .then((value) {
                                  Provider.of<ProductController>(Get.context!,
                                      listen: false)
                                      .getStockOutProductList(1, LocalizationController.apiLanguageCode(Get.context!));
                                  Provider.of<ProductController>(Get.context!,
                                      listen: false)
                                      .getSellerProductList(
                                    Provider.of<ProfileController>(Get.context!,
                                        listen: false)
                                        .userInfoModel!
                                        .id
                                        .toString(),
                                    1,
                                    LocalizationController.apiLanguageCode(Get.context!),
                                    '',
                                    filterSearchModel: FilterModel(reload: true),
                                  );
                                });
        },
      ),
    );
  }
}
