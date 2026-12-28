import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottle_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_name_widget.dart';
import 'package:syriacosmeticsmanger/common/controller/tutorial_controller.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/srock_limit_model.dart';
import 'package:syriacosmeticsmanger/features/product/screens/stock_out_product_screen.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

/// What runs low in the stock, over the bar at the foot of the app until it is answered: looked at, put
/// away for now, or for good. It steps aside while the page under it is scrolled.
class CookiesWidget extends StatelessWidget {
  const CookiesWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final ProductController products = context.watch<ProductController>();
    final StockLimitStatus? low = products.stockLimitStatus;
    final int count = low?.productCount ?? 0;
    if (count == 0 ||
        !products.showCookies ||
        products.isShowCookies() ||
        !context.watch<TutorialController>().isVisible) {
      return const SizedBox.shrink();
    }

    return Positioned(
      left: 12,
      right: 12,
      bottom: Dimensions.floatingNavClearance - 6,
      child: LavkooPaneWidget(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 6, 6),
        corner: 24,
        child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
          Row(children: <Widget>[
            if (count == 1)
              LavkooPhotoWidget(
                  url: low?.product?.thumbnailFullUrl?.path ?? '',
                  width: 52,
                  height: 52)
            else
              const LavkooBottleWidget(
                  bottle: LavkooBottle.square,
                  level: .16,
                  state: LavkooLevel.low,
                  height: 58),
            const SizedBox(width: 12),
            Expanded(child: _Words(low: low!)),
            IconButton(
                tooltip: getTranslated('close', context),
                onPressed: () => products.setShowCookie(false, notify: true),
                icon: const Icon(Icons.close_rounded)),
          ]),
          Row(children: <Widget>[
            TextButton(
                onPressed: products.setShowCookies,
                child: Text(getTranslated('dont_show_again', context)!)),
            const Spacer(),
            TextButton(
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                        builder: (_) => const StockOutProductScreen())),
                child: Text(getTranslated('click_to_view', context)!)),
          ]),
        ]),
      ),
    );
  }
}

class _Words extends StatelessWidget {
  const _Words({required this.low});

  final StockLimitStatus low;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isOne = low.productCount == 1;
    final TextStyle name =
        LavkooType.words(15, FontWeight.w800, palette.text).copyWith(height: 1.35);

    return Semantics(
      liveRegion: true,
      hint: getTranslated('warning', context),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (isOne)
              LavkooProductNameWidget(
                  name: low.product?.name, maxLines: 1, style: name)
            else
              Text(
                  getTranslated('more_products_have_low_stock', context)!
                      .replaceFirst('{products}',
                          Counted.products.inWords(context, low.productCount!)),
                  style: name),
            const SizedBox(height: 2),
            Text(
                getTranslated(
                    isOne ? 'this_product_is_low' : 'there_isnt_enough_quantity',
                    context)!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: LavkooType.note.copyWith(color: palette.secondText)),
          ]),
    );
  }
}
