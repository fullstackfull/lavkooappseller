import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_price.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/helper/copy_number.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/helper/open_outside.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/served_words.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How the price in the shop comes about, and what is asked on top of it.
class ProductPriceReceiptWidget extends StatelessWidget {
  const ProductPriceReceiptWidget({super.key, required this.product});

  final Product product;

  String _taxes(BuildContext context) => listed(context, <String>[
        for (final TaxVats tax in product.taxVats ?? const <TaxVats>[])
          if ((tax.tax?.taxRate ?? 0) > 0)
            '${tax.tax?.name ?? ''} ${AmountInWords.percent(tax.tax!.taxRate!.toStringAsFixed(2), language: AmountInWords.languageOf(context))}',
      ]);

  bool _isTaxedOnTop(BuildContext context) {
    final ConfigModel? config = context.read<SplashController>().configModel;

    return _taxes(context).isNotEmpty &&
        config?.systemTaxType == 'product_wise' &&
        config?.systemTaxIncludeStatus == 0;
  }

  @override
  Widget build(BuildContext context) {
    final ProductPrice price = ProductPrice.of(context, product);

    return LavkooReceiptWidget(
      margin: const EdgeInsets.fromLTRB(16, 22, 16, 0),
      head: Text(getTranslated('price_information', context)!,
          style:
              LavkooType.title.copyWith(color: LavkooPalette.of(context).text)),
      lines: <Widget>[
        LavkooFactWidget(
            name: getTranslated('unit_price', context)!,
            value: price.before ?? price.now),
        if (price.off != null)
          LavkooFactWidget(
              name: getTranslated('discount', context)!, value: price.off!),
        if (_isTaxedOnTop(context))
          LavkooFactWidget(
              name: getTranslated('tax', context)!, value: _taxes(context)),
        if (product.productType != 'digital')
          LavkooFactWidget(
              name: getTranslated('shipping_cost', context)!,
              value: PriceConverter.convertPrice(
                  context, product.shippingCost ?? 0,
                  money: product.money)),
      ],
      total: price.before == null
          ? null
          : LavkooFactWidget(
              name: getTranslated('price_after_discount', context)!,
              value: price.now,
              isStrong: true),
    );
  }
}

/// What it is, for somebody who looks for it on a shelf or in a list. Its number is copied by a touch.
class ProductFactsWidget extends StatelessWidget {
  const ProductFactsWidget(
      {super.key, required this.product, this.brand, this.category});

  final Product product;
  final String? brand;
  final String? category;

  @override
  Widget build(BuildContext context) {
    final bool isDigital = product.productType == 'digital';

    return LavkooGroupWidget(
      title: getTranslated('general_information', context)!,
      child: Column(children: <Widget>[
        if (brand?.isNotEmpty ?? false)
          LavkooFactWidget(
              name: getTranslated('brand', context)!, value: brand!),
        if (category?.isNotEmpty ?? false)
          LavkooFactWidget(
              name: getTranslated('category', context)!, value: category!),
        LavkooFactWidget(
            name: getTranslated('product_type', context)!,
            value: getTranslated('${product.productType}', context) ?? ''),
        if (isDigital && product.digitalProductType != null)
          LavkooFactWidget(
              name: getTranslated('when_the_file_is_given', context)!,
              value: getTranslated(product.digitalProductType, context)!),
        if (!isDigital && product.unit != null)
          LavkooFactWidget(
              name: getTranslated('product_unit', context)!,
              value: ServedWords.ofUnit(product.unit!, context)),
        if (product.code?.isNotEmpty ?? false)
          LavkooFactWidget(
              name: getTranslated('product_sku', context)!,
              valueWidget: _Number(number: product.code!)),
      ]),
    );
  }
}

class _Number extends StatelessWidget {
  const _Number({required this.number});

  final String number;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPressWidget(
      onTap: () => copyNumber(context, number),
      label: '${getTranslated('copy', context)} $number',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
          Flexible(
            child: Text(number,
                textDirection: TextDirection.ltr,
                style: LavkooType.figure(17, weight: 500, color: palette.text)),
          ),
          const SizedBox(width: 8),
          Icon(Icons.content_copy_rounded, size: 18, color: palette.accent),
        ]),
      ),
    );
  }
}

/// How it looks to somebody who finds it with a search engine.
class ProductInASearchWidget extends StatelessWidget {
  const ProductInASearchWidget({super.key, required this.look});

  final MetaSeoInfo look;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String picture = look.imageFullUrl?.path ?? '';

    return LavkooGroupWidget(
      title: getTranslated('product_seo_and_meta_data', context)!,
      child: Container(
        margin: const EdgeInsets.only(top: 4, bottom: 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: palette.fill,
            borderRadius: BorderRadius.circular(LavkooShape.input)),
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    LavkooNameText(
                        look.metaTitle ??
                            getTranslated('meta_title_not_found', context)!,
                        style:
                            LavkooType.title.copyWith(color: palette.primary)),
                    const SizedBox(height: 5),
                    LavkooNameText(
                        look.metaDescription ??
                            getTranslated(
                                'meta_description_not_found', context)!,
                        style: LavkooType.note
                            .copyWith(height: 1.6, color: palette.secondText)),
                  ],
                ),
              ),
              if (picture.isNotEmpty) ...<Widget>[
                const SizedBox(width: 14),
                LavkooPhotoWidget(url: picture, width: 72, height: 72),
              ],
            ]),
      ),
    );
  }
}

/// The film of the product, which plays where it is kept.
class ProductFilmWidget extends StatelessWidget {
  const ProductFilmWidget({super.key, required this.address});

  final String address;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: LavkooPressWidget(
        onTap: () => openOutside(context, address),
        label: getTranslated('product_video', context),
        child: Row(children: <Widget>[
          LavkooNicheWidget(
            width: 96,
            height: 92,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Icon(Icons.play_circle_outline_rounded,
                  size: 40, color: palette.accent),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(getTranslated('product_video', context)!,
                    style: LavkooType.title.copyWith(color: palette.text)),
                const SizedBox(height: 4),
                Text(getTranslated('youtube_video_link', context)!,
                    style: LavkooType.note.copyWith(color: palette.mutedText)),
                Text(address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.ltr,
                    style: LavkooType.note.copyWith(color: palette.mutedText)),
              ],
            ),
          ),
          Icon(Icons.open_in_new_rounded, size: 20, color: palette.mutedText),
        ]),
      ),
    );
  }
}
