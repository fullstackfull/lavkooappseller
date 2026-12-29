import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stock_niche_widget.dart';
import 'package:syriacosmeticsmanger/data/model/image_full_url.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_price.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/served_words.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The sizes and shades a product is sold in, each a bottle of its own on one shelf; of a digital product its files.
class ProductChoicesWidget extends StatelessWidget {
  const ProductChoicesWidget(
      {super.key, required this.product, required this.files});

  final Product product;
  final List<DigitalVariation> files;

  @override
  Widget build(BuildContext context) {
    final List<Variation> kinds = product.variation ?? const <Variation>[];
    final int limit = context.select<ShopController?, int>(
        (ShopController? shop) => shop?.shopModel?.reorderLevel ?? 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        LavkooSectionTitleWidget(
          title: getTranslated('variation', context)!,
          note: Counted.choices.inWords(context, kinds.length + files.length),
          padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
        ),
        if (kinds.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: <Widget>[
                for (final Variation kind in kinds)
                  LavkooStockNicheWidget(
                    product: product.id ?? 0,
                    left: kind.qty ?? 0,
                    limit: limit,
                    isRunningLow: limit > 0 ? null : false,
                    name: ServedWords.ofKind(kind.type ?? '', context),
                    note: ProductPrice.of(context, product,
                            unitPrice: kind.price ?? 0)
                        .now,
                    width: 118,
                  ),
              ],
            ),
          ),
        for (final (int index, DigitalVariation file) in files.indexed)
          ProductFileWidget(
            name: file.variantKey ?? '',
            price: ProductPrice.of(context, product, unitPrice: file.price ?? 0)
                .now,
            index: index,
            file: product.digitalProductType == 'ready_product'
                ? (file.fileFullUrl ?? ImageFullUrl())
                : null,
          ),
      ],
    );
  }
}

/// One file of a digital product, and the way to fetch it where there is one already.
class ProductFileWidget extends StatelessWidget {
  const ProductFileWidget({
    super.key,
    required this.name,
    required this.index,
    this.price,
    this.file,
  });

  final String name;
  final String? price;

  /// Which of the files of the page this one is.
  final int index;
  final ImageFullUrl? file;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 6, 8),
      decoration: BoxDecoration(
          color: palette.surface,
          border: Border.all(color: palette.border),
          borderRadius: BorderRadius.circular(LavkooShape.input)),
      constraints: const BoxConstraints(minHeight: 60),
      child: Row(children: <Widget>[
        Icon(Icons.insert_drive_file_outlined,
            size: 24, color: palette.secondText),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LavkooNameText(name,
                  style: LavkooType.label.copyWith(color: palette.text)),
              if (price != null)
                LavkooFigureText(price!, size: 16, color: palette.secondText),
            ],
          ),
        ),
        if (file != null)
          Consumer<OrderDetailsController>(
            builder:
                (BuildContext context, OrderDetailsController downloads, _) =>
                    LavkooIconButtonWidget(
              icon: Icons.download_rounded,
              label: getTranslated('download_now', context)!,
              isBusy: downloads.isDownloadLoading &&
                  downloads.downloadIndex == index,
              onTap: () => downloads.productDownload(
                  url: file!.path ?? '',
                  fileName: file!.key ?? '',
                  index: index),
            ),
          ),
      ]),
    );
  }
}
