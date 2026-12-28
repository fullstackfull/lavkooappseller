import 'package:syriacosmeticsmanger/helper/open_outside.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'dart:isolate';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_field_widget.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_row_widget.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/data/model/image_full_url.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_tab_view_screen.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/category_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product_details/controllers/product_details_controller.dart';
import 'package:syriacosmeticsmanger/features/product_details/enums/preview_type.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/audio_preview.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/download_preview_file.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/image_preview.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/pdf_preview_flutter.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/video_preview.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/helper/product_helper.dart';
import 'package:syriacosmeticsmanger/localization/served_words.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';

import 'package:syriacosmeticsmanger/core/app_context.dart';

class ProductDetailsWidget extends StatefulWidget {
  final Product? productModel;
  const ProductDetailsWidget({super.key, this.productModel});

  @override
  State<ProductDetailsWidget> createState() => _ProductDetailsWidgetState();
}

class _ProductDetailsWidgetState extends State<ProductDetailsWidget> {

  @override
  void initState() {
    super.initState();
    Provider.of<ProductDetailsController>(context, listen: false).updateVisibleProductDescription(widget.productModel?.details ?? '', isInitialize: true, isUpdate: false);
  }

  String _vatText() => [
    for (final vat in (widget.productModel?.taxVats ?? []).where((vat) => (vat.tax?.taxRate ?? 0) > 0))
      '${vat.tax?.name ?? ''} ${vat.tax?.taxRate?.toStringAsFixed(2) ?? '0.00'}%',
  ].join(', ');

  @override
  Widget build(BuildContext context) {
    final Product product = widget.productModel!;

    return Consumer2<ProductDetailsController, CategoryController>(
      builder: (context, productDetailsController, _, __) => Column(children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              Provider.of<ProductDetailsController>(context, listen: false).getProductDetails(product.id);
              Provider.of<CategoryController>(context, listen: false).getCategoryList(context, null, LocalizationController.apiLanguageCode(context));
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              children: [
                _ProductHead(product: product).animateSectionEntrance(index: 1),
                if (product.requestStatus == 1) _visibility(productDetailsController, product),
                _prices(product).animateSectionEntrance(index: 2),
                if ((product.variation?.isNotEmpty ?? false) || (product.digitalVariation?.isNotEmpty ?? false)) _variations(product),
                _general(product).animateSectionEntrance(index: 3),
                TitleAndDescriptionWidget(
                  translations: productDetailsController.productDetails?.translations ?? [],
                  languageList: Provider.of<SplashController>(context, listen: false).configModel!.languageList ?? [],
                  productModel: product,
                ),
                if ((product.metaSeoInfo?.metaTitle?.isNotEmpty ?? false) || (product.metaSeoInfo?.metaDescription?.isNotEmpty ?? false)) _search(product),
                if (product.videoUrl?.isNotEmpty ?? false) _video(product),
              ],
            ),
          ),
        ),
        LavkooBottomBarWidget(children: [
          FilledButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddProductTabView(product: product, fromHome: false))),
            icon: const Icon(Icons.edit_outlined, size: 20),
            label: Text(getTranslated('edit_product', context)!),
          ),
        ]),
      ]),
    );
  }

  /// Whether buyers see it, which only a product that was approved can be asked.
  Widget _visibility(ProductDetailsController details, Product product) {
    final bool isOn = (details.productDetails ?? product).status == 1;

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: LavkooSwitchFieldWidget(
        title: getTranslated('shown_in_the_shop', context)!,
        note: getTranslated(isOn ? 'shown_in_the_shop_on' : 'shown_in_the_shop_off', context),
        value: isOn,
        onChanged: details.productDetails == null ? null : (bool value) => details.productStatusOnOff(context, product.id, value ? 1 : 0),
      ),
    );
  }

  Widget _prices(Product product) {
    final config = Provider.of<SplashController>(Get.context!, listen: false).configModel;
    final discount = ProductRowWidget.discountOf(product);

    return LavkooGroupWidget(
      title: getTranslated('price_information', context)!,
      child: Column(children: [
        LavkooFactWidget(name: getTranslated('unit_price', context)!, value: PriceConverter.convertPrice(context, product.unitPrice ?? 0)),
        if ((discount.amount ?? 0) > 0)
          LavkooFactWidget(
            name: getTranslated('discount', context)!,
            value: discount.type == 'flat' ? PriceConverter.convertPrice(context, discount.amount) : '${discount.amount}%'.replaceFirst('.0%', '%'),
          ),
        if ((product.taxVats?.isNotEmpty ?? false) && config?.systemTaxType == 'product_wise' && config?.systemTaxIncludeStatus == 0)
          LavkooFactWidget(name: getTranslated('tax', context)!, value: _vatText()),
        if (product.productType == 'physical')
          LavkooFactWidget(
            name: getTranslated('shipping_cost', context)!,
            value: PriceConverter.convertPrice(context, double.tryParse(product.shippingCost.toString()) ?? 0),
          ),
      ]),
    );
  }

  Widget _variations(Product product) {
    final List<Widget> rows = [
      for (final Variation variation in product.variation ?? []) _VariationWidget(physicalProduct: variation, productModel: product),
      for (final (int index, DigitalVariation variation) in (product.digitalVariation ?? <DigitalVariation>[]).indexed)
        _VariationWidget(digitalProduct: variation, productModel: product, index: index),
    ];

    return LavkooGroupWidget(
      title: '${getTranslated('variation', context)!} (${rows.length})',
      child: Column(children: [
        for (final (int index, Widget row) in rows.indexed) ...[
          if (index > 0) const Divider(height: 13),
          row,
        ],
      ]),
    );
  }

  Widget _general(Product product) {
    final bool isPhysical = product.productType == 'physical';

    return LavkooGroupWidget(
      title: getTranslated('general_information', context)!,
      child: Column(children: [
        if (isPhysical && product.brand?.name != null) LavkooFactWidget(name: getTranslated('brand', context)!, value: product.brand!.name!),
        if (product.category?.name?.isNotEmpty ?? false) LavkooFactWidget(name: getTranslated('category', context)!, value: product.category!.name!),
        LavkooFactWidget(
          name: getTranslated('product_type', context)!,
          value: '${getTranslated('${product.productType}', context)}${product.productType == 'digital' ? ' (${getTranslated('${product.digitalProductType}', context)})' : ''}',
        ),
        if (isPhysical) ...[
          LavkooFactWidget(name: getTranslated('product_unit', context)!, value: product.unit == null ? '' : ServedWords.ofUnit(product.unit!, context)),
          LavkooFactWidget(name: getTranslated('current_stock', context)!, value: '${product.currentStock ?? 0}'),
        ],
        LavkooFactWidget(name: getTranslated('product_sku', context)!, value: product.code ?? ''),
      ]),
    );
  }

  Widget _search(Product product) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String picture = product.metaSeoInfo?.imageFullUrl?.path ?? '';

    return LavkooGroupWidget(
      title: getTranslated('product_seo_and_meta_data', context)!,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(product.metaSeoInfo?.metaTitle ?? getTranslated('meta_title_not_found', context)!, style: robotoMedium.copyWith(fontSize: 14.5, color: palette.text)),
            const SizedBox(height: 4),
            Text(product.metaSeoInfo?.metaDescription ?? getTranslated('meta_description_not_found', context)!, style: robotoRegular.copyWith(fontSize: 13, height: 1.6, color: palette.mutedText)),
          ]),
        ),
        if (picture.isNotEmpty) ...[
          const SizedBox(width: 12),
          ClipRRect(borderRadius: BorderRadius.circular(LavkooShape.inner), child: CustomImageWidget(image: picture, width: 64, height: 64, fit: BoxFit.cover)),
        ],
      ]),
    );
  }

  Widget _video(Product product) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooCardWidget(
      onTap: () => openOutside(context, product.videoUrl ?? ''),
      child: Row(children: [
        Icon(Icons.play_circle_outline_rounded, size: 28, color: palette.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(getTranslated('product_video', context)!, style: robotoBold.copyWith(fontSize: 15, color: palette.text)),
            Text('${getTranslated('youtube_video_link', context)!}: ${product.videoUrl}', maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText)),
          ]),
        ),
        Icon(Icons.open_in_new_rounded, size: 19, color: palette.mutedText),
      ]),
    );
  }
}

/// Its pictures, its name, what it costs a buyer and where it stands with the platform.
class _ProductHead extends StatelessWidget {
  const _ProductHead({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final discount = ProductRowWidget.discountOf(product);
    final bool isOff = (discount.amount ?? 0) > 0;
    final bool hasPreview = product.productType == 'digital' && product.previewFileFullUrl != null && product.previewFileFullUrl?.path != '';
    final bool hasFile = product.digitalProductType == 'ready_product' && product.digitalFileReady != null && (product.digitalVariation?.isEmpty ?? true);

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Pictures(product: product, isOnClearance: discount.isClearance),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 14, 4, 4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(product.name ?? '', style: robotoBold.copyWith(fontSize: 17, height: 1.45, color: palette.text)),
            const SizedBox(height: 8),
            Wrap(spacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(
                PriceConverter.convertPrice(context, product.unitPrice, discountType: discount.type, discount: discount.amount),
                style: robotoBold.copyWith(fontSize: 22, color: palette.primary),
              ),
              if (isOff)
                Text(
                  PriceConverter.convertPrice(context, product.unitPrice),
                  style: robotoRegular.copyWith(fontSize: 14, color: palette.mutedText, decoration: TextDecoration.lineThrough),
                ),
            ]),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              switch (product.requestStatus) {
                0 => LavkooPillWidget(text: getTranslated('new_request', context)!, color: palette.warning),
                1 => LavkooPillWidget(text: getTranslated('approved', context)!, color: palette.success),
                _ => LavkooPillWidget(text: getTranslated('denied', context)!, color: palette.error),
              },
              if (product.productType == 'physical')
                LavkooPillWidget(
                  text: (product.currentStock ?? 0) > 0 ? '${product.currentStock} ${getTranslated('in_stock', context)}' : getTranslated('stock_out', context)!,
                  color: (product.currentStock ?? 0) > 0 ? palette.primary : palette.warning,
                ),
            ]),
            if ((product.deniedNote?.isNotEmpty ?? false) && product.requestStatus == 2)
              LavkooNoticeWidget(
                margin: const EdgeInsets.only(top: 12),
                icon: Icons.info_outline_rounded,
                color: palette.error,
                title: getTranslated('denied_note', context)!,
                child: Text(product.deniedNote!),
              ),
            if (hasPreview || hasFile)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(children: [
                  if (hasPreview)
                    TextButton.icon(
                      onPressed: () => showPreview(product.previewFileFullUrl?.path ?? '', product.name ?? '', product.previewFileFullUrl?.key ?? '', context),
                      icon: const Icon(Icons.visibility_outlined, size: 20),
                      label: Text(getTranslated('see_preview', context)!),
                    ),
                  const Spacer(),
                  if (hasFile) _DownloadButton(index: 1, onTap: () => _downloadProduct(1, product.digitalFileReadyFullUrl!)),
                ]),
              ),
          ]),
        ),
      ]),
    );
  }

  void _downloadProduct (int index,  ImageFullUrl digitalProduct) {
    String url = digitalProduct.path ?? '';

    String filename = digitalProduct.key ?? '';

    Provider.of<OrderDetailsController>(Get.context!, listen: false).productDownload(
        url: url,
        fileName: filename,
        index: index
    );
  }
}

class _DownloadButton extends StatelessWidget {
  const _DownloadButton({required this.index, required this.onTap});

  /// Which of the files of the page this one is.
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Consumer<OrderDetailsController>(
    builder: (context, orderDetails, _) => LavkooIconButtonWidget(
      icon: Icons.download_rounded,
      label: getTranslated('download_now', context)!,
      isBusy: orderDetails.isDownloadLoading && orderDetails.downloadIndex == index,
      onTap: onTap,
    ),
  );
}

/// The first picture large and the others beneath it. Touching one shows it over the whole screen.
class _Pictures extends StatefulWidget {
  const _Pictures({required this.product, required this.isOnClearance});

  final Product product;
  final bool isOnClearance;

  @override
  State<_Pictures> createState() => _PicturesState();
}

class _PicturesState extends State<_Pictures> {
  int _shown = 0;

  late final List<String> _pictures = [
    '${widget.product.thumbnailFullUrl?.path}',
    for (final picture in widget.product.imagesFullUrl ?? []) '${picture.path}',
  ];

  void _enlarge() => showDialog<void>(context: context, builder: (_) => _LargePictures(pictures: _pictures, first: _shown));

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(children: [
      Stack(children: [
        AspectRatio(
          aspectRatio: 1.35,
          child: Material(
            color: palette.surfaceAlt,
            borderRadius: BorderRadius.circular(LavkooShape.inner),
            clipBehavior: Clip.antiAlias,
            child: InkWell(onTap: _enlarge, child: CustomImageWidget(image: _pictures[_shown], fit: BoxFit.contain)),
          ),
        ),
        if (widget.isOnClearance) const DiscountTagWidget(),
      ]),
      if (_pictures.length > 1) ...[
        const SizedBox(height: 10),
        SizedBox(
          height: 56,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _pictures.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) => InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => setState(() => _shown = index),
              child: Container(
                width: 56,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: index == _shown ? palette.primary : palette.border, width: index == _shown ? 2 : 1),
                ),
                child: ClipRRect(borderRadius: BorderRadius.circular(9), child: CustomImageWidget(image: _pictures[index], fit: BoxFit.cover)),
              ),
            ),
          ),
        ),
      ],
    ]);
  }
}

class _LargePictures extends StatelessWidget {
  const _LargePictures({required this.pictures, required this.first});

  final List<String> pictures;
  final int first;

  @override
  Widget build(BuildContext context) => Dialog.fullscreen(
    backgroundColor: LavkooPalette.of(context).background,
    child: SafeArea(
      child: Column(children: [
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: IconButton(tooltip: getTranslated('close', context), onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close_rounded)),
        ),
        Expanded(
          child: PageView(
            controller: PageController(initialPage: first),
            children: [
              for (final String picture in pictures) InteractiveViewer(maxScale: 4, child: CustomImageWidget(image: picture, fit: BoxFit.contain)),
            ],
          ),
        ),
      ]),
    ),
  );
}

void showPreview(String url, String productName, String fileName, BuildContext context) {
  final PreviewType type = ProductHelper.getFileType(url);

  showDialog(
    context: context,
    builder: (BuildContext context) => Dialog(
      insetPadding: const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      child: switch (type) {
        PreviewType.pdf => PdfPreview(url: url, fileName: productName),
        PreviewType.image => ImagePreview(url: url, fileName: productName),
        PreviewType.video => VideoPreview(url: url, fileName: productName),
        PreviewType.audio => AudioPreview(url: url, fileName: productName),
        PreviewType.others => DownloadPreview(url: url, fileName: fileName),
      },
    ),
  );
}

class _VariationWidget extends StatefulWidget {
  final Variation? physicalProduct;
  final DigitalVariation? digitalProduct;
  final Product? productModel;
  final int? index;

  const _VariationWidget({ this.physicalProduct, this.digitalProduct, this.productModel, this.index});

  @override
  State<_VariationWidget> createState() => _VariationWidgetState();
}

class _VariationWidgetState extends State<_VariationWidget> {


  final ReceivePort _port = ReceivePort();

  @override
  void initState() {
    super.initState();

    IsolateNameServer.registerPortWithName(_port.sendPort, 'downloader_send_port');
    _port.listen((dynamic data) {
      setState((){ });
    });

    FlutterDownloader.registerCallback(downloadCallback);

    super.initState();
  }

  static void downloadCallback(String id, int status, int progress) {
    final SendPort? send = IsolateNameServer.lookupPortByName('downloader_send_port');
    send?.send([id, status, progress]);
  }


  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isPhysical = widget.physicalProduct != null;
    final int left = widget.physicalProduct?.qty ?? 0;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: LavkooShape.touch),
      child: Row(children: [
        Expanded(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text((isPhysical ? widget.physicalProduct?.type : widget.digitalProduct?.variantKey) ?? '',
                maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: 14, color: palette.text)),
            Text(PriceConverter.convertPrice(context, isPhysical ? widget.physicalProduct?.price : widget.digitalProduct?.price),
                style: robotoRegular.copyWith(fontSize: 13, color: palette.mutedText)),
          ]),
        ),
        const SizedBox(width: 12),
        if (isPhysical)
          Text('$left ${getTranslated('in_stock', context)}',
              style: robotoMedium.copyWith(fontSize: 14, color: left > 0 ? palette.text : palette.warning))
        else if (widget.productModel?.digitalProductType == 'ready_product')
          _DownloadButton(index: widget.index!, onTap: () => _downloadProduct(widget.index!, widget.digitalProduct!)),
      ]),
    );
  }

  void _downloadProduct (int index,  DigitalVariation digitalProduct) {
    String url = digitalProduct.fileFullUrl?.path ?? '';

    String filename = digitalProduct.file ?? '';

    Provider.of<OrderDetailsController>(context, listen: false).productDownload(
        url: url,
        fileName: filename,
        index: index
    );
  }
}

class TitleAndDescriptionWidget extends StatefulWidget {
  final List<Translations> translations;
  final List<Language> languageList;
  final Product? productModel;

  const TitleAndDescriptionWidget({
    super.key,
    required this.translations,
    required this.languageList,
    required this.productModel,
  });

  @override
  State<TitleAndDescriptionWidget> createState() => _TitleAndDescriptionWidgetState();
}

class _TitleAndDescriptionWidgetState extends State<TitleAndDescriptionWidget> {
  int _selectedIndex = 0;

  String _getTranslation(String locale, String key) {
    Translations? t = widget.translations.firstWhere((tr) => tr.locale == locale
        && tr.key == key, orElse: () => Translations(value: ""),
    );
    return t.value ?? "";
  }

  @override
  Widget build(BuildContext context) {
    final List<Language> languages = widget.languageList;
    final LavkooPalette palette = LavkooPalette.of(context);

    if (languages.isEmpty) return const SizedBox();
    final locale = languages[_selectedIndex].code!.toLowerCase();

    String title = _getTranslation(locale, 'name');
    String description = _getTranslation(locale, 'description');
    if (LocalizationController.apiLanguageCode(context) == locale) {
      title = widget.productModel?.name ?? '';
      description = widget.productModel?.details ?? '';
    }
    if (title.trim().isEmpty) {
      title = widget.productModel?.name ?? '';
    }
    if (description.trim().isEmpty) {
      description = widget.productModel?.details ?? '';
    }

    final TextStyle name = robotoMedium.copyWith(fontSize: 12.5, color: palette.mutedText);

    return LavkooGroupWidget(
      title: getTranslated('title_and_description', context)!,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (languages.length > 1) ...[
          LavkooChoicesWidget<int>(
            padding: EdgeInsets.zero,
            choices: {for (final (int index, Language language) in languages.indexed) index: ServedWords.ofLanguage(language.name ?? '', context)},
            chosen: _selectedIndex,
            onChosen: (int index) => setState(() => _selectedIndex = index),
          ),
          const SizedBox(height: 14),
        ],
        Text(getTranslated('title_text', context)!, style: name),
        const SizedBox(height: 2),
        Text(title.isNotEmpty ? title : getTranslated('no_title', context)!, style: robotoMedium.copyWith(fontSize: 14.5, height: 1.5, color: palette.text)),
        const SizedBox(height: 12),
        Text(getTranslated('description', context)!, style: name),
        const SizedBox(height: 2),
        ExpandableHtmlText(htmlData: description.isNotEmpty ? description : "<p>${getTranslated('no_description', context)}</p>"),
      ]),
    );
  }
}

class ExpandableHtmlText extends StatefulWidget {
  final String htmlData;
  const ExpandableHtmlText({super.key, required this.htmlData});

  @override
  State<ExpandableHtmlText> createState() => _ExpandableHtmlTextState();
}

class _ExpandableHtmlTextState extends State<ExpandableHtmlText> {
  bool _expanded = false;
  bool _isLongText = false;

  String get plainText => widget.htmlData.replaceAll(RegExp(r"<[^>]*>"), "").trim();

  @override
  void didUpdateWidget(covariant ExpandableHtmlText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.htmlData != widget.htmlData) {
      _measureText();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureText());
  }

  void _measureText() {
    final span = TextSpan(
      text: plainText,
      style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
    );

    final tp = TextPainter(
      text: span,
      maxLines: 3,
      textDirection: TextDirection.ltr,
    );

    if (!mounted) return;

    tp.layout(maxWidth: MediaQuery.of(context).size.width - 60);

    if (mounted) {
      setState(() => _isLongText = tp.didExceedMaxLines);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextStyle words = robotoRegular.copyWith(fontSize: 14, height: 1.7, color: LavkooPalette.of(context).text);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _expanded
          ? Html(data: widget.htmlData, style: {
              "body": Style(
                fontSize: FontSize(14),
                color: LavkooPalette.of(context).text,
                margin: Margins.zero,
                padding: HtmlPaddings.zero,
              ),
            })
          : Text(htmlToReadableText(plainText), maxLines: 3, overflow: TextOverflow.ellipsis, style: words),
      if (_isLongText)
        TextButton(
          style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: AlignmentDirectional.centerStart),
          onPressed: () => setState(() => _expanded = !_expanded),
          child: Text(getTranslated(_expanded ? 'see_less' : 'see_more', context) ?? ''),
        ),
    ]);
  }

  String htmlToReadableText(String html) {
    return html
      .replaceAll(RegExp(r'<\s*br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n\n')

      .replaceAll(RegExp(r'<li>', caseSensitive: false), '• ')
      .replaceAll(RegExp(r'</li>', caseSensitive: false), '\n')

      .replaceAll(RegExp(r'<[^>]*>'), '')

      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&quot;', '"')
      .replaceAll('&apos;', "'")
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')

      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
  }}

class DiscountTagWidget extends StatelessWidget {
  const DiscountTagWidget({
    super.key,
    this.positionedTop = 0,
    this.positionedLeft = 0,
    this.positionedRight = 0,
  });

  final double positionedTop;
  final double positionedLeft;
  final double positionedRight;

  @override
  Widget build(BuildContext context) {
    final bool isLtr  = Provider.of<LocalizationController>(context, listen: false).isLtr;
    return Positioned(
      top: positionedTop,
      left: isLtr ? positionedLeft : null,
      right: !isLtr ? positionedRight : null,
      child: Image.asset(Images.clearanceDiscountIcon, height: 25, width: 25),
    );
  }
}
