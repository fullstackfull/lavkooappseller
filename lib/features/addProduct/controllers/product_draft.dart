import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/data/model/image_full_url.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_image_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_tax_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/digital_product_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/variation_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/add_product_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/attribute_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/category_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/file_upload_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/image_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/tax_vat_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/variant_type_model.dart';
import 'package:syriacosmeticsmanger/features/ai/controllers/ai_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/category_controller.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/waiting_change.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/written_languages.dart';

/// A picture the shop has at its address, or one that was just chosen and lies on this phone only.
typedef PictureSource = ({String? path, String? address});

/// The chapters a product is written in.
enum ProductChapter { basics, pictures, kinds, price, search }

/// One answer of the form that can be missing or wrong, with the chapter it stands in.
enum ProductPart {
  name(ProductChapter.basics),
  description(ProductChapter.basics),
  category(ProductChapter.basics),
  unit(ProductChapter.basics),
  code(ProductChapter.basics),
  mainPicture(ProductChapter.pictures),
  furtherPictures(ProductChapter.pictures),
  film(ProductChapter.pictures),
  options(ProductChapter.kinds),
  shadePictures(ProductChapter.kinds),
  kindPrices(ProductChapter.kinds),
  kindStocks(ProductChapter.kinds),
  sortsOfFile(ProductChapter.kinds),
  extensions(ProductChapter.kinds),
  files(ProductChapter.kinds),
  filePrices(ProductChapter.kinds),
  fileCodes(ProductChapter.kinds),
  theFile(ProductChapter.kinds),
  price(ProductChapter.price),
  discount(ProductChapter.price),
  stock(ProductChapter.price),
  smallestOrder(ProductChapter.price),
  shipping(ProductChapter.price),
  tax(ProductChapter.price);

  const ProductPart(this.chapter);

  final ProductChapter chapter;
}

/// A product while it is being written: what is there, what is still missing, and the way it is sent.
///
/// The answers themselves stand in the controllers of the form. The draft opens them for one product, watches them, and
/// never writes into the product of the page that opened it.
class ProductDraft extends ChangeNotifier {
  ProductDraft.of(BuildContext context,
      {Product? original, bool isCopy = false})
      : original = isCopy ? original : _asAskedFor(original),
        _isCopy = isCopy && original != null,
        form = context.read<AddProductController>(),
        pictures = context.read<AddProductImageController>(),
        kinds = context.read<VariationController>(),
        files = context.read<DigitalProductController>(),
        taxes = context.read<AddProductTaxController>(),
        categories = context.read<CategoryController>(),
        brands = context.read<ProductController?>(),
        helper = context.read<AiController>(),
        _platform = context.read<SplashController>(),
        _shop = context.read<ShopController?>() {
    _lay(context);
    _watch();
    _asOpened = _written;
  }

  /// A change that waits is gone on with, so that saving the form again does not take it back.
  static Product? _asAskedFor(Product? product) =>
      switch (product?.waitingChange) {
        final WaitingChange change when change.isWaiting => change.product,
        _ => product,
      };

  /// The product that is edited or that a new one is made after, or nothing for a new one of its own.
  final Product? original;

  /// Everything is read from [original], and it stays as it is: what is sent is a product of its own.
  final bool _isCopy;
  bool get isNew => isBlank || _isCopy;

  /// It began with nothing written.
  bool get isBlank => original == null;

  /// The money of a product that is there. A new one is priced in the money the app works in.
  ProductMoney? get money => isNew ? null : original!.money;

  final AddProductController form;
  final AddProductImageController pictures;
  final VariationController kinds;
  final DigitalProductController files;
  final AddProductTaxController taxes;
  final CategoryController categories;
  final ProductController? brands;
  final AiController helper;
  final SplashController _platform;
  final ShopController? _shop;

  final TextEditingController _seoTitleController = TextEditingController();
  TextEditingController get seoTitle => _seoTitleController;
  final TextEditingController _seoDescriptionController =
      TextEditingController();
  TextEditingController get seoDescription => _seoDescriptionController;

  final List<String> _tags = <String>[];
  List<String> get tags => List<String>.unmodifiable(_tags);

  void addTag(String tag) {
    if (tag.trim().isNotEmpty && !_tags.contains(tag.trim())) {
      _tags.add(tag.trim());
    }
    notifyListeners();
  }

  void removeTag(int place) {
    _tags.removeAt(place);
    notifyListeners();
  }

  ConfigModel? get platform => _platform.configModel;
  List<Language> get languages => platform?.languageList ?? <Language>[];
  bool get mayBeDigital => platform?.digitalProductSetting == '1';
  bool get _areBrandsUsed => platform?.brandSetting == '1';
  bool get hasBrands => _areBrandsUsed && isPhysical;
  bool get chaptersAskTheHelper =>
      helper.requestTypeImage && platform?.isAiFeatureActive == 1;

  void _lay(BuildContext context) {
    final Product? product = original;

    form.fill(context, product, isCopy: _isCopy);
    files
      ..emptyDigitalProductData()
      ..setDigitalProductTypeIndex(
          product?.digitalProductType == 'ready_product' ? 1 : 0, false)
      ..setPreviewData(
          _isCopy || (product?.previewFileFullUrl?.path?.isEmpty ?? true));
    if (product != null) files.setAuthorPublishingData(product);
    kinds.setCurrentStock(
        '${_isCopy && !_keepsItsFigures ? 0 : product?.currentStock ?? 1}');
    pictures.removeProductImage();
    taxes.setProductVatTax(product?.taxVats);
    categories
      ..removeCategory()
      ..resetCategory();
    brands?.setBrandIndex(0, false);
    helper
      ..setRequestType(false)
      ..initializeKeyWords();

    seoTitle.text = product?.metaSeoInfo?.metaTitle ?? product?.metaTitle ?? '';
    seoDescription.text =
        product?.metaSeoInfo?.metaDescription ?? product?.metaDescription ?? '';
    _tags.addAll(<String>[
      for (final tag in product?.tags ?? const [])
        if (tag.tag case final String written) written,
    ]);
  }

  /// An amount in the money of one market says nothing in another.
  bool get _keepsItsFigures => ProductMoney.isThatOfTheApp(original?.money);

  // What is watched: every controller, and every field that stands in one of them right now.

  Set<Listenable> _watched = <Listenable>{};
  late String _asOpened;

  Iterable<TextEditingController> get _fields => <TextEditingController>[
        ...form.titleControllerList,
        ...form.descriptionControllerList,
        form.productCode,
        form.barcode,
        form.unitPriceController,
        form.discountController,
        form.shippingCostController,
        form.minimumOrderQuantityController,
        form.youtubeLinkController,
        form.maxSnippetController,
        form.maxImagePreviewController,
        kinds.totalQuantityController,
        seoTitle,
        seoDescription,
        for (final VariantTypeModel kind
            in kinds.variantTypeList) ...<TextEditingController>[
          kind.controller,
          kind.qtyController,
        ],
        for (final FileUploadModel file
            in _allFiles) ...<TextEditingController>[
          file.priceController!,
          file.skuController!,
        ],
      ];

  Iterable<FileUploadModel> get _allFiles =>
      files.variationFileList.expand((List<FileUploadModel> sort) => sort);

  void _watch() {
    final Set<Listenable> now = <Listenable>{
      form,
      pictures,
      kinds,
      files,
      taxes,
      categories,
      if (brands case final ProductController brands) brands,
      ..._fields,
    };
    for (final Listenable gone in _watched.difference(now)) {
      gone.removeListener(_changed);
    }
    for (final Listenable come in now.difference(_watched)) {
      come.addListener(_changed);
    }
    _watched = now;
  }

  void _changed() {
    _faults = null;
    _watch();
    notifyListeners();
  }

  bool _isGone = false;

  @override
  void dispose() {
    _isGone = true;
    for (final Listenable source in _watched) {
      source.removeListener(_changed);
    }
    seoTitle.dispose();
    seoDescription.dispose();
    super.dispose();
  }

  /// Something was written that would be lost by leaving.
  bool get isChanged => !isReading && !_isTaken && _written != _asOpened;

  String get _written => <Object?>[
        for (final TextEditingController field in _fields) field.text,
        form.unitValue,
        form.productTypeIndex,
        form.discountTypeIndex,
        form.taxTypeIndex,
        form.isMultiply,
        form.isAttributeActive,
        form.imagePreviewSelectedType,
        form.metaSeoInfo?.toJson(),
        categories.categoryIndex,
        categories.subCategoryIndex,
        categories.subSubCategoryIndex,
        brands?.brandIndex,
        for (final AttributeModel attribute
            in kinds.attributeList ?? const <AttributeModel>[])
          if (attribute.active) ...<Object?>[
            attribute.attribute.id,
            ...attribute.variants
          ],
        pictures.selectedLogoFile?.path,
        pictures.selectedMetaImageFile?.path,
        for (final ImageModel picture in <ImageModel>[
          ...pictures.imagesWithColor,
          ...pictures.withoutColor
        ])
          picture.image?.path,
        files.digitalProductTypeIndex,
        files.selectedFileForImport?.path,
        files.digitalProductPreview?.path,
        ...files.selectedAuthors,
        ...files.selectedPublishingHouse,
        ...files.selectedDigitalVariation,
        ...files.digitalVariationExtantion,
        for (final FileUploadModel file in _allFiles) file.file?.path,
        for (final TaxVatModel tax in taxes.selectedTaxList) tax.id,
        ..._tags,
      ].join('\u0001');

  // Reading what a product has already.

  /// The file customers get already. A new product is given one of its own.
  String? get keptFile => isNew ? null : original!.digitalFileReady;

  bool _isReading = false;
  bool _areKindsRead = false;
  bool _arePicturesRead = false;

  /// The product that is edited, or made another of, is not there yet.
  bool get isReading => _isReading && !isBlank;

  /// Why an edited product cannot be shown whole. It is not saved then: what was not read would be lost.
  String? get whyNotRead => isBlank || _isReading
      ? null
      : form.whyNotRead() ?? kinds.whyNotRead() ?? pictures.whyNotRead();

  /// Reads whatever was not read yet, and leaves alone what is already written.
  Future<void> load(BuildContext context) async {
    final String language = LocalizationController.apiLanguageCode(context);
    final bool isFirst = !_areKindsRead && !_isReading;
    _isReading = true;
    _faults = null;
    scheduleMicrotask(_tell);

    await Future.wait(<Future<void>>[
      if (!isBlank && form.editProduct == null)
        form.getEditProduct(original!.id,
            isForACopy: _isCopy, keepsItsFigures: !_isCopy || _keepsItsFigures),
      _readKindsAndPictures(context, language),
      if (taxes.taxVatList.isEmpty) taxes.getTaxVatList(),
      if (categories.categoryList == null)
        categories.getCategoryList(context, original, language),
      if (_areBrandsUsed && brands != null) _readBrands(context, language),
      if (_platform.colorList?.isEmpty ?? true) _platform.getColorList(),
      if (platform?.isAiFeatureActive == 1) helper.generateLimitCheck(),
    ]);
    if (_isGone) return;

    _isReading = false;
    if (isFirst && !isBlank) _asOpened = _written;
    _changed();
  }

  /// Once more, where they could not be read before.
  Future<void> readTheKinds(BuildContext context) => _readKindsAndPictures(
      context, LocalizationController.apiLanguageCode(context));

  Future<void> _readKindsAndPictures(
      BuildContext context, String language) async {
    if (!_areKindsRead) {
      await kinds.getAttributeList(context, original, language,
          isCopy: _isCopy, keepsItsFigures: !_isCopy || _keepsItsFigures);
      _areKindsRead = kinds.whyNotRead() == null;
    }
    if (isBlank || !_areKindsRead) return;
    if (!_arePicturesRead || pictures.whyNotRead() != null) {
      await pictures.getProductImage('${original!.id}', isForACopy: _isCopy);
      _arePicturesRead = pictures.whyNotRead() == null;
    }
  }

  static const int _noBrand = 1;
  static const int _brandsBegin = 2;

  Future<void> _readBrands(BuildContext context, String language) async {
    await brands!.getBrandList(context, language);
    if (original == null) return;

    final int place = brands!.brandList
            ?.indexWhere((brand) => brand.id == original!.brandId) ??
        -1;
    brands!.setBrandIndex(place < 0 ? _noBrand : place + _brandsBegin, true);
  }

  // What is written, in the words the pages need.

  bool get isPhysical => form.productTypeIndex == 0;
  bool get isAReadyFile => !isPhysical && files.digitalProductTypeIndex == 1;

  /// It comes in several kinds, and some of them are there.
  bool get hasKinds =>
      form.isAttributeActive &&
      (isPhysical
          ? kinds.variantTypeList.isNotEmpty
          : files.selectedDigitalVariation.isNotEmpty);
  bool get hasShades =>
      isPhysical && form.isAttributeActive && kinds.hasColours;
  int get countOfKinds =>
      isPhysical ? kinds.variantTypeList.length : _allFiles.length;

  List<ProductColors> get shades => <ProductColors>[
        if (hasShades)
          for (final (int place, String? code) in kinds.colorCodeList.indexed)
            ProductColors(
                name:
                    kinds.attributeList!.first.variants.elementAtOrNull(place),
                code: code),
      ];

  /// How many pieces of it there are.
  int get pieces => numberOf(kinds.totalQuantityController).toInt();

  /// In the language of the reader where it is written in it, or in any other.
  String nameFor(BuildContext context) =>
      _bestOf(context, form.titleControllerList);
  String descriptionFor(BuildContext context) =>
      _bestOf(context, form.descriptionControllerList);

  String _bestOf(BuildContext context, List<TextEditingController> texts) {
    return <String>[
      texts.elementAtOrNull(languageOf(context))?.text.trim() ?? '',
      for (final TextEditingController text in texts) text.text.trim(),
    ].firstWhere((String words) => words.isNotEmpty, orElse: () => '');
  }

  /// The place of the reader's own language among those of the shop, whose codes are not always the codes of a language.
  int languageOf(BuildContext context) {
    final String own = LocalizationController.apiLanguageCode(context);
    final int place =
        languages.indexWhere((Language language) => language.code == own);
    if (place >= 0) return place;

    final int alike = languages.indexWhere((Language language) =>
        WrittenLanguages.directionOf(language.code ?? '') ==
        WrittenLanguages.directionOf(own));

    return alike < 0 ? 0 : alike;
  }

  CategoryModel? get category =>
      _at(categories.categoryIndex, categories.categoryList);

  /// A list of the form begins with "none".
  static T? _at<T>(int? place, List<T>? list) =>
      (place ?? 0) < 1 ? null : list?.elementAtOrNull(place! - 1);

  String? get brandName {
    final int place = (brands?.brandIndex ?? 0) - _brandsBegin;

    return !hasBrands || place < 0
        ? null
        : brands!.brandList?.elementAtOrNull(place)?.name;
  }

  /// What the helper has to know before it can write about the rest, in the words of the reader.
  String? whyTheHelperCannotBegin(BuildContext context) {
    final String? missing = nameFor(context).isEmpty
        ? 'product_name_required'
        : descriptionFor(context).isEmpty
            ? 'product_description_required'
            : null;

    return missing == null ? null : getTranslated(missing, context);
  }

  static double numberOf(TextEditingController field) =>
      double.tryParse(field.text.trim()) ?? 0;

  double get price => numberOf(form.unitPriceController);

  /// What a customer pays for one piece.
  double get reducedPrice {
    final double discount = numberOf(form.discountController);

    return form.discountTypeIndex == 0
        ? price - price * discount / 100
        : price - discount;
  }

  /// Every picture that will be shown, addresses and files alike, the main one first.
  int get countOfPictures =>
      (hasMainPicture ? 1 : 0) +
      pictures.imagesWithoutColor.length +
      pictures.withoutColor.length;

  /// A film that can be shown where the product is sold.
  bool get hasAFilm => form.youtubeLinkController.text.contains(_embeddedFilm);

  bool get hasMainPicture =>
      pictures.selectedLogoFile != null ||
      (original?.thumbnail?.isNotEmpty ?? false);

  // What is missing.

  Map<ProductPart, String>? _faults;
  Map<ProductPart, String> get faults => _faults ??= _look();

  final Set<ProductChapter> _tried = <ProductChapter>{};
  final Set<ProductChapter> _visited = <ProductChapter>{};

  /// From now on the chapter says beside every field what is wrong with it.
  void tries(ProductChapter chapter) {
    if (_tried.add(chapter)) notifyListeners();
  }

  void visit(ProductChapter chapter) => _visited.add(chapter);
  bool wasVisited(ProductChapter chapter) => _visited.contains(chapter);

  bool hasFaults(ProductChapter chapter) =>
      faults.keys.any((ProductPart part) => part.chapter == chapter);

  /// It is complete, and somebody has seen it. The chapters that ask nothing are not done by themselves; of a product made
  /// after another, only what it is called has to be looked at.
  bool isDone(ProductChapter chapter) =>
      !hasFaults(chapter) &&
      (!isNew ||
          (_isCopy && chapter != ProductChapter.basics) ||
          _visited.contains(chapter));

  ProductChapter? get firstUndone => ProductChapter.values
      .where((ProductChapter chapter) => !isDone(chapter))
      .firstOrNull;

  /// What is wrong with [part], once its chapter was to be finished.
  String? fault(ProductPart part, BuildContext context) =>
      _tried.contains(part.chapter) && faults.containsKey(part)
          ? getTranslated(faults[part], context)
          : null;

  ProductPart? firstFaultOf(ProductChapter chapter) => faults.keys
      .where((ProductPart part) => part.chapter == chapter)
      .firstOrNull;

  /// The first fault of [chapter] in words, for the page that lists the chapters.
  String? whatIsMissing(ProductChapter chapter, BuildContext context) {
    final ProductPart? part = firstFaultOf(chapter);

    return part == null ? null : getTranslated(faults[part], context);
  }

  static final RegExp _code = RegExp(r'^[A-Za-z0-9]{6,20}$');
  static const String _embeddedFilm = 'youtube.com/embed/';

  Map<ProductPart, String> _look() => <ProductPart, String>{
        ..._lookAtTheBasics(),
        ..._lookAtThePictures(),
        if (form.isAttributeActive || isAReadyFile)
          ...isPhysical ? _lookAtTheKinds() : _lookAtTheFiles(),
        ..._lookAtThePrice(),
      };

  /// Where in the languages of the shop [texts] still has nothing.
  Iterable<int> emptyLanguagesOf(List<TextEditingController> texts) => <int>[
        for (final (int place, TextEditingController text) in texts.indexed)
          if (text.text.trim().isEmpty) place,
      ];

  static bool _isAnyEmpty(Iterable<TextEditingController> fields) =>
      fields.any((TextEditingController field) => field.text.trim().isEmpty);

  Map<ProductPart, String> _lookAtTheBasics() {
    final String code = form.productCode.text.trim();
    final String unit = form.unitValue ?? '';

    return <ProductPart, String>{
      if (_isAnyEmpty(form.titleControllerList))
        ProductPart.name: 'please_input_all_title',
      if (_isAnyEmpty(form.descriptionControllerList))
        ProductPart.description: 'please_input_all_des',
      if (_categoryIds.isEmpty) ProductPart.category: 'select_a_category',
      if (isPhysical && unit.isEmpty) ProductPart.unit: 'select_a_unit',
      if (code.isEmpty)
        ProductPart.code: 'product_code_is_required'
      else if (code.length < 6 || code == '000000')
        ProductPart.code: 'product_code_minimum_6_digit'
      else if (!_code.hasMatch(code))
        ProductPart.code: 'code_of_letters_and_digits',
    };
  }

  Map<ProductPart, String> _lookAtThePictures() {
    final String film = form.youtubeLinkController.text.trim();
    final bool hasNone = pictures.withoutColor.isEmpty &&
        (pictures.productReturnImageList?.isEmpty ?? true);

    return <ProductPart, String>{
      if (!hasMainPicture) ProductPart.mainPicture: 'upload_thumbnail_image',
      if (!hasShades && hasNone)
        ProductPart.furtherPictures: 'upload_product_image',
      if (film.isNotEmpty && !hasAFilm)
        ProductPart.film: 'provide_embedded_link',
    };
  }

  Map<ProductPart, String> _lookAtTheKinds() => <ProductPart, String>{
        if (kinds.attributeList?.any((AttributeModel attribute) =>
                attribute.active && attribute.variants.isEmpty) ??
            false)
          ProductPart.options: 'add_at_least_one_variant_for_every_attribute',
        if (kinds.variantTypeList
            .any((VariantTypeModel kind) => numberOf(kind.controller) <= 0))
          ProductPart.kindPrices: 'enter_price_for_every_variant',
        if (_isAnyEmpty(kinds.variantTypeList
            .map((VariantTypeModel kind) => kind.qtyController)))
          ProductPart.kindStocks: 'enter_quantity_for_every_variant',
        if (hasShades && pictures.imagesWithColor.any(_hasNoPicture))
          ProductPart.shadePictures:
              isNew ? 'upload_product_color_image' : 'please_add_color_image',
      };

  static bool _hasNoPicture(ImageModel shade) =>
      shade.image == null &&
      (shade.colorImage?.imageName?.path?.isEmpty ?? true);

  Map<ProductPart, String> _lookAtTheFiles() {
    if (!form.isAttributeActive) {
      return <ProductPart, String>{
        if (files.selectedFileForImport == null && (keptFile?.isEmpty ?? true))
          ProductPart.theFile: 'please_choose_digital_product',
      };
    }

    return <ProductPart, String>{
      if (files.selectedDigitalVariation.isEmpty)
        ProductPart.sortsOfFile: 'select_at_least_one_file_type_to_work',
      if (files.digitalVariationExtantion
          .any((List<String> extensions) => extensions.isEmpty))
        ProductPart.extensions: 'digital_product_variation_empty',
      if (isAReadyFile &&
          _allFiles.any((FileUploadModel file) => file.fileName == null))
        ProductPart.files: 'digital_product_file_empty',
      if (_isAnyEmpty(
          _allFiles.map((FileUploadModel file) => file.priceController!)))
        ProductPart.filePrices: 'digital_product_price_empty',
      if (_isAnyEmpty(
          _allFiles.map((FileUploadModel file) => file.skuController!)))
        ProductPart.fileCodes: 'digital_product_sku_empty',
    };
  }

  Map<ProductPart, String> _lookAtThePrice() => <ProductPart, String>{
        if (price <= 0) ProductPart.price: 'enter_unit_price',
        if (price > 0 && reducedPrice <= 0)
          ProductPart.discount: 'discount_stays_under_the_price',
        if (isPhysical && kinds.totalQuantityController.text.trim().isEmpty)
          ProductPart.stock: 'enter_total_quantity',
        if (numberOf(form.minimumOrderQuantityController) < 1)
          ProductPart.smallestOrder: 'enter_minimum_order_quantity',
        if (isPhysical && form.shippingCostController.text.trim().isEmpty)
          ProductPart.shipping: 'enter_shipping_cost',
        if (taxesAreAsked && taxes.selectedTaxList.isEmpty)
          ProductPart.tax: 'please_add_your_product_tax',
      };

  /// Every product has taxes of its own, and they come on top of its price.
  bool get taxesAreAsked =>
      platform?.systemTaxType == 'product_wise' &&
      platform?.systemTaxIncludeStatus == 0;

  // The way it is sent.

  bool _isSending = false;
  bool get isSending => _isSending;
  bool _isTaken = false;

  /// How many files the server has taken in, and how many go to it before the product.
  int _sent = 0;
  int get sent => _sent;
  int _toSend = 0;
  int get toSend => _toSend;

  /// Sends the pictures and the file, then the product that names them. It stops where something is refused: a product is
  /// not saved without the picture it was given.
  Future<void> send(BuildContext context) async {
    _isSending = true;
    _sent = 0;
    _toSend = _uploads.length;
    notifyListeners();

    pictures.forgetTheUploadsOfTheLastTry();
    if (!form.isAttributeActive) _comesInOneKind();
    _mainPicture = original?.thumbnail;
    _sharedPicture = original?.metaImage;

    bool isTaken = true;
    for (final Future<bool> Function(BuildContext) upload in _uploads) {
      isTaken = context.mounted && await upload(context);
      if (!isTaken) break;
      _sent++;
      notifyListeners();
    }
    if (isTaken && context.mounted) {
      _isTaken = await form.addProduct(context, _product(context), _words(),
          _mainPicture, _sharedPicture, isNew, <String>[..._tags]);
    }
    if (_isTaken) _tickTheGuide();

    _isSending = false;
    _tell();
  }

  void _tell() {
    if (!_isGone) notifyListeners();
  }

  String? _mainPicture;
  String? _sharedPicture;

  List<Future<bool> Function(BuildContext)> get _uploads =>
      <Future<bool> Function(BuildContext)>[
        if (pictures.thumbnailImageModel case final ImageModel picture)
          (BuildContext context) => pictures.addProductImage(context, picture,
              (_, String? name, __, ___) => _mainPicture = name),
        if (pictures.metaImageModel case final ImageModel picture)
          (BuildContext context) => pictures.addProductImage(context, picture,
              (_, String? name, __, ___) => _sharedPicture = name),
        if (hasShades &&
            pictures.imagesWithColor
                .any((ImageModel shade) => shade.image != null))
          pictures.onUploadColorImages,
        for (final ImageModel picture in pictures.withoutColor)
          (BuildContext context) =>
              pictures.addProductImage(context, picture, (_, __, ___, ____) {}),
        if (isAReadyFile &&
            !form.isAttributeActive &&
            files.selectedFileForImport != null)
          (BuildContext context) => files.uploadDigitalProduct(
              context.read<AuthController>().getUserToken()),
      ];

  void _comesInOneKind() {
    kinds.takeAllKindsAway();
    files.takeAllKindsAway();
  }

  AddProductModel _words() => AddProductModel(
        titleList: <String>[
          for (final TextEditingController title in form.titleControllerList)
            title.text.trim(),
        ],
        descriptionList: form.descriptionsToSave,
        languageList: <String?>[
          for (final Language language in languages) language.code,
        ],
        colorCodeList: <String?>[if (hasShades) ...kinds.colorCodeList],
        videoUrl: form.youtubeLinkController.text.trim(),
      );

  Product _product(BuildContext context) {
    double inItsMoney(TextEditingController field) =>
        PriceConverter.systemCurrencyToDefaultCurrency(
            numberOf(field), context);

    return Product(
      id: isNew ? null : original?.id,
      productType: isPhysical ? 'physical' : 'digital',
      digitalProductType: files.digitalProductTypeIndex == 0
          ? 'ready_after_sell'
          : 'ready_product',
      digitalFileReady: form.isAttributeActive
          ? null
          : files.digitalProductFileName ?? keptFile,
      code: form.productCode.text.trim(),
      barcode: _barcode,
      unit: form.unitValue,
      brandId: hasBrands ? _brandId : null,
      categoryIds: _categoryIds,
      unitPrice: inItsMoney(form.unitPriceController),
      discount: form.discountTypeIndex == 0
          ? numberOf(form.discountController)
          : inItsMoney(form.discountController),
      discountType: form.discountType,
      shippingCost: inItsMoney(form.shippingCostController),
      multiplyWithQuantity: form.isMultiply ? 1 : 0,
      taxIds: <int?>[
        for (final TaxVatModel tax in taxes.selectedTaxList) tax.id,
      ],
      taxModel: form.taxTypeIndex == 0 ? 'include' : 'exclude',
      currentStock: pieces,
      minimumOrderQty: numberOf(form.minimumOrderQuantityController).toInt(),
      metaTitle: seoTitle.text.trim(),
      metaDescription: seoDescription.text.trim(),
    )
      ..money = money
      ..waitingChange = isNew ? null : original?.waitingChange;
  }

  /// Named only where it was changed, so that a product read without one keeps what the server has.
  String? get _barcode {
    final String written = form.barcode.text.trim();

    return written == (isNew ? '' : original?.barcode ?? '') ? null : written;
  }

  /// "No brand" is a brand of its own at the server.
  int get _brandId {
    final int place = (brands?.brandIndex ?? 0) - _brandsBegin;

    return place < 0 ? 0 : brands!.brandList?.elementAtOrNull(place)?.id ?? 0;
  }

  /// The category and the two under it, as far as they are chosen. Where the list was not read, a product keeps its own.
  List<CategoryIds> get _categoryIds {
    if (categories.categoryList == null) {
      return <CategoryIds>[...?original?.categoryIds];
    }

    return <CategoryIds>[
      if (category?.id case final int id) CategoryIds(id: '$id'),
      if (_at(categories.subCategoryIndex, categories.subCategoryList)?.id
          case final int id)
        CategoryIds(id: '$id'),
      if (_at(categories.subSubCategoryIndex, categories.subSubCategoryList)?.id
          case final int id)
        CategoryIds(id: '$id'),
    ];
  }

  static const String _guide = 'add_new_product';

  /// The guide of a new shop has one step less, now that its product was taken in.
  void _tickTheGuide() {
    final Map<String, dynamic>? guide = _shop?.shopModel?.setupGuideApp;
    if (guide == null || guide[_guide] == 1) return;

    _shop!
      ..updateTutorialFlow(_guide)
      ..updateSetupGuideApp(_guide, 1);
  }

  PictureSource? get mainPicture => hasMainPicture
      ? (
          path: pictures.selectedLogoFile?.path,
          address: original?.thumbnailFullUrl?.path
        )
      : null;

  /// What stands beside the link of the product when it is passed on: chosen for it, or nothing where the main one serves.
  PictureSource? get sharingPicture {
    final String? kept = (original?.metaSeoInfo == null
            ? original?.metaImageFullUrl
            : original!.metaSeoInfo!.imageFullUrl)
        ?.path;
    final String? picked = pictures.selectedMetaImageFile?.path;

    return picked == null && (kept?.isEmpty ?? true)
        ? null
        : (path: picked, address: kept);
  }

  List<PictureSource> get furtherPictures => <PictureSource>[
        for (final ImageFullUrl kept in pictures.imagesWithoutColor)
          (path: null, address: kept.path),
        for (final ImageModel picked in pictures.withoutColor)
          (path: picked.image?.path, address: null),
      ];
}
