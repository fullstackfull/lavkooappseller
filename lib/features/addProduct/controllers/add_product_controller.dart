import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_image_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/digital_product_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/variation_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/add_product_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/edt_product_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/edt_product_model.dart'
    as edited show Translations;
import 'package:syriacosmeticsmanger/features/addProduct/domain/services/add_product_service_interface.dart';
import 'package:syriacosmeticsmanger/features/ai/domain/models/ai_meta_seo_model.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/screens/product_list_screen.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';
import 'package:syriacosmeticsmanger/helper/number_of.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/helper/product_helper.dart';
import 'package:syriacosmeticsmanger/helper/tells_what_was_not_read.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What is written down of a product, and the way it is sent.
class AddProductController extends ChangeNotifier with TellsWhatWasNotRead {
  AddProductController({required this.shopServiceInterface});

  final AddProductServiceInterface shopServiceInterface;

  static const List<String> imagePreviewType = <String>[
    'large',
    'medium',
    'small'
  ];

  /// One of each for every language of the shop.
  List<TextEditingController> _titleControllerList = <TextEditingController>[];
  List<TextEditingController> get titleControllerList => _titleControllerList;

  List<TextEditingController> _descriptionControllerList =
      <TextEditingController>[];
  List<TextEditingController> get descriptionControllerList =>
      _descriptionControllerList;

  /// The descriptions as they were written elsewhere, with their headings and lists, beside their bare words.
  List<({String bare, String written})> _descriptionsAsTheyWere =
      <({String bare, String written})>[];

  final TextEditingController productCode = TextEditingController();
  final TextEditingController barcode = TextEditingController();
  final TextEditingController unitPriceController = TextEditingController();
  final TextEditingController discountController = TextEditingController();
  final TextEditingController shippingCostController = TextEditingController();
  final TextEditingController minimumOrderQuantityController =
      TextEditingController();
  final TextEditingController youtubeLinkController = TextEditingController();
  final TextEditingController maxSnippetController =
      TextEditingController(text: '-1');

  /// How many seconds of its film may be shown where the product is found.
  final TextEditingController maxImagePreviewController =
      TextEditingController(text: '-1');

  String? _unitValue;
  String? get unitValue => _unitValue;

  /// 0 is sent in a parcel, 1 is a file.
  int _productTypeIndex = 0;
  int get productTypeIndex => _productTypeIndex;

  /// 0 is a part of the price, 1 an amount.
  int _discountTypeIndex = 0;
  int get discountTypeIndex => _discountTypeIndex;
  String get discountType => _discountTypeIndex == 0 ? 'percent' : 'flat';

  /// 0 is inside the price, 1 comes on top of it.
  int _taxTypeIndex = -1;
  int get taxTypeIndex => _taxTypeIndex;

  /// The way of every piece is paid for, not only that of the parcel.
  bool _isMultiply = false;
  bool get isMultiply => _isMultiply;

  /// It comes in kinds: in shades, in sizes, in sorts of file.
  bool _isAttributeActive = false;
  bool get isAttributeActive => _isAttributeActive;

  String _imagePreviewSelectedType = imagePreviewType.first;
  String get imagePreviewSelectedType => _imagePreviewSelectedType;

  MetaSeoInfo? _metaSeoInfo = MetaSeoInfo();
  MetaSeoInfo? get metaSeoInfo => _metaSeoInfo;

  EditProductModel? _editProduct;
  EditProductModel? get editProduct => _editProduct;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Lays out what [product] has already, or an empty form. The words in every language are read by [getEditProduct].
  /// Writes [product] into the form. A new one made after it gets a code of its own, no barcode, and the amounts only where
  /// they are in the money it will be sold in.
  void fill(BuildContext context, Product? product, {bool isCopy = false}) {
    final bool keepsItsFigures =
        !isCopy || ProductMoney.isThatOfTheApp(product?.money);
    String inItsMoney(double? amount) =>
        PriceConverter.convertPriceWithoutSymbol(
            context, keepsItsFigures ? amount ?? 0 : 0,
            money: isCopy ? null : product?.money);

    _editProduct = null;
    productCode.text = product == null || isCopy
        ? ProductHelper.generateSKU()
        : product.code ?? '';
    barcode.text = isCopy ? '' : product?.barcode ?? '';
    unitPriceController.text = product == null || !keepsItsFigures
        ? ''
        : inItsMoney(product.unitPrice);
    shippingCostController.text =
        product == null ? '0' : inItsMoney(product.shippingCost);
    minimumOrderQuantityController.text = '${product?.minimumOrderQty ?? 1}';
    youtubeLinkController.text = product?.videoUrl ?? '';

    _discountTypeIndex =
        product == null || product.discountType == 'percent' ? 0 : 1;
    discountController.text = product == null
        ? '0'
        : _discountTypeIndex == 0
            ? typed(product.discount ?? 0)
            : inItsMoney(product.discount);

    _unitValue = product?.unit;
    _productTypeIndex = product?.productType == 'digital' ? 1 : 0;
    _taxTypeIndex = product?.taxModel == 'include' ? 0 : 1;
    _isMultiply = product?.multiplyWithQuantity == 1;
    _isAttributeActive = (product?.variation?.isNotEmpty ?? false) ||
        (product?.digitalVariation?.isNotEmpty ?? false) ||
        (product?.colors?.isNotEmpty ?? false);

    resetMetaSeoInfo();
    if (product == null) {
      getTitleAndDescriptionList(_languages, null);
    } else {
      _titleControllerList = <TextEditingController>[];
      _descriptionControllerList = <TextEditingController>[];
    }
  }

  List<Language> get _languages =>
      Provider.of<SplashController>(Get.context!, listen: false)
          .configModel
          ?.languageList ??
      <Language>[];

  void setTitle(int index, String title, {bool isUpdate = false}) {
    _titleControllerList[index].text = title;
    if (isUpdate) notifyListeners();
  }

  void setDescription(int index, String description) {
    _descriptionControllerList[index].text = description;
  }

  void getTitleAndDescriptionList(
      List<Language> languageList, EditProductModel? edtProduct) {
    _titleControllerList = <TextEditingController>[
      for (final Language language in languageList)
        TextEditingController(
            text: _writtenIn(language.code, 'name', edtProduct) ??
                edtProduct?.name),
    ];
    _descriptionsAsTheyWere = <({String bare, String written})>[
      for (final Language language in languageList)
        _withItsBareWords(
            _writtenIn(language.code, 'description', edtProduct) ??
                edtProduct?.details ??
                ''),
    ];
    _descriptionControllerList = <TextEditingController>[
      for (final ({String bare, String written}) description
          in _descriptionsAsTheyWere)
        TextEditingController(text: description.bare),
    ];
  }

  static ({String bare, String written}) _withItsBareWords(String written) =>
      (bare: ProductHelper.htmlToPlainText(written), written: written);

  /// What the shop wrote in one language. The shop's default language has none of its own: its words are the product's name and details.
  String? _writtenIn(String? code, String part, EditProductModel? product) {
    for (final edited.Translations written
        in product?.translations ?? const <edited.Translations>[]) {
      if (written.locale == code &&
          written.key == part &&
          (written.value ?? '').isNotEmpty) {
        return written.value;
      }
    }

    return null;
  }

  /// The descriptions to be saved: one that was not touched keeps the headings and lists it was given elsewhere.
  List<String> get descriptionsToSave => <String>[
        for (final (int index, TextEditingController typed)
            in _descriptionControllerList.indexed)
          typed.text == _descriptionsAsTheyWere.elementAtOrNull(index)?.bare
              ? _descriptionsAsTheyWere[index].written
              : typed.text.trim(),
      ];

  void setValueForUnit(String? unit, {bool notify = false}) {
    _unitValue = unit;
    if (notify) notifyListeners();
  }

  void setProductTypeIndex(int index, bool notify) {
    _productTypeIndex = index;
    if (notify) notifyListeners();
  }

  void setDiscountTypeIndex(int index, bool notify) {
    _discountTypeIndex = index;
    if (notify) notifyListeners();
  }

  void setTaxTypeIndex(int index, bool notify) {
    _taxTypeIndex = index;
    if (notify) notifyListeners();
  }

  void toggleMultiply() {
    _isMultiply = !_isMultiply;
    notifyListeners();
  }

  void setIsAttributeActive(bool isActive, {bool notify = false}) {
    _isAttributeActive = isActive;
    if (notify) notifyListeners();
  }

  void setImagePreviewType(String type, bool notify) {
    _imagePreviewSelectedType = type;
    if (notify) notifyListeners();
  }

  /// Reads the words of a product in every language, its files and how it may be found.
  Future<void> getEditProduct(int? id,
      {bool isForACopy = false, bool keepsItsFigures = true}) async {
    _editProduct = null;
    readsAgain();
    final ApiResponse answer = await shopServiceInterface.getEditProduct(id);
    if (answer.response?.statusCode == 200) {
      final EditProductModel product =
          EditProductModel.fromJson(answer.response!.data);
      if (product.seoInfo != null) {
        convertSeoInfoToMetaSeoInfo(product.seoInfo!);
      }
      getTitleAndDescriptionList(_languages, product);
      Provider.of<DigitalProductController>(Get.context!, listen: false)
          .initDigitalProductVariation(product,
              isForACopy: isForACopy, keepsItsFigures: keepsItsFigures);
      _editProduct = product;
    } else {
      wasNotRead(answer);
    }
    notifyListeners();
  }

  /// The server keeps the words a page is written with ("", "noindex", "noarchive"), and wants to hear "index" or a flag.
  void convertSeoInfoToMetaSeoInfo(SeoInfo seoInfo) {
    String flag(String? kept) =>
        kept == null || kept.isEmpty || kept == '0' ? '0' : '1';

    _metaSeoInfo = MetaSeoInfo(
        metaIndex: seoInfo.index == 'noindex' ? 'noindex' : 'index',
        metaNoFollow: seoInfo.noFollow,
        metaNoImageIndex: flag(seoInfo.noImageIndex),
        metaNoArchive: flag(seoInfo.noArchive),
        metaNoSnippet: flag(seoInfo.noSnippet),
        metaMaxSnippet: seoInfo.maxSnippet,
        metaMaxSnippetValue: seoInfo.maxSnippetValue,
        metaMaxVideoPreview: seoInfo.maxVideoPreview,
        metaMaxVideoPreviewValue: seoInfo.maxVideoPreviewValue,
        metaMaxImagePreview: seoInfo.maxImagePreview,
        metaMaxImagePreviewValue: seoInfo.maxImagePreviewValue,
        imageFullUrl: seoInfo.imageFullUrl);
    _showTheLimits();
  }

  void resetMetaSeoInfo() {
    _metaSeoInfo = MetaSeoInfo();
    _showTheLimits();
  }

  static const String _noLimit = '-1';

  void _showTheLimits() {
    final MetaSeoInfo info = _metaSeoInfo!;
    maxSnippetController.text = info.metaMaxSnippetValue ?? _noLimit;
    maxImagePreviewController.text = info.metaMaxVideoPreviewValue ?? _noLimit;
    _imagePreviewSelectedType =
        imagePreviewType.contains(info.metaMaxImagePreviewValue)
            ? info.metaMaxImagePreviewValue!
            : imagePreviewType.first;
  }

  /// Takes over how the helper would have the product found.
  void updateMetaSeoInfo(AiMetaSEOModel? suggested) {
    final MetaSeoInfo? info = _metaSeoInfo;
    if (suggested?.data == null || info == null) return;

    final data = suggested!.data!;
    String flag(int? value) => (value ?? 0) == 0 ? '0' : '1';

    info
      ..metaIndex = data.metaIndex == 'noindex' || data.metaIndex == '0'
          ? 'noindex'
          : 'index'
      ..metaNoFollow = (data.metaNoFollow ?? 0) == 0 ? '0' : 'nofollow'
      ..metaNoImageIndex = flag(data.metaNoImageIndex)
      ..metaNoArchive = flag(data.metaNoArchive)
      ..metaNoSnippet = flag(data.metaNoSnippet)
      ..metaMaxSnippet = flag(data.metaMaxSnippet)
      ..metaMaxSnippetValue = data.metaMaxSnippetValue?.toString()
      ..metaMaxVideoPreview = flag(data.metaMaxVideoPreview)
      ..metaMaxVideoPreviewValue = data.metaMaxVideoPreviewValue?.toString()
      ..metaMaxImagePreview = flag(data.metaMaxImagePreview)
      ..metaMaxImagePreviewValue = data.metaMaxImagePreviewValue;
    _showTheLimits();
    notifyListeners();
  }

  void updateState() => notifyListeners();

  void setMetaSeoData(Product product) {
    _metaSeoInfo?.metaMaxImagePreviewValue = _imagePreviewSelectedType;
    product.metaSeoInfo = _metaSeoInfo;
  }

  void emptyDigitalProductData() =>
      Provider.of<DigitalProductController>(Get.context!, listen: false)
          .emptyDigitalProductData();

  /// Saves the product. One that was taken in leaves the form behind and goes to the products; answers whether it was.
  Future<bool> addProduct(
      BuildContext context,
      Product product,
      AddProductModel addProduct,
      String? thumbnail,
      String? metaImage,
      bool isAdd,
      List<String?> tags) async {
    _isLoading = true;
    notifyListeners();

    final AddProductImageController pictures =
        Provider.of<AddProductImageController>(context, listen: false);
    final VariationController kinds =
        Provider.of<VariationController>(context, listen: false);
    final DigitalProductController digital =
        Provider.of<DigitalProductController>(context, listen: false);
    final String token =
        Provider.of<AuthController>(context, listen: false).getUserToken();
    final bool isPhysical = _productTypeIndex == 0;
    final Map<String, dynamic> variationFields =
        kinds.processVariantData(context);
    kinds.onClearColorVariations(addProduct);
    setMetaSeoData(product);

    final ApiResponse answer = await shopServiceInterface.addProduct(
        product,
        addProduct,
        variationFields,
        pictures.productReturnImageList,
        thumbnail,
        metaImage,
        isAdd,
        isPhysical && kinds.hasColours,
        pictures.colorImageObject,
        tags,
        digital.digitalProductFileName,
        isPhysical
            ? DigitalVariationModel()
            : digital.getDigitalVariationModel(),
        !isPhysical && digital.selectedDigitalVariation.isNotEmpty,
        token);

    final bool isTaken = answer.response?.statusCode == 200;
    if (isTaken) {
      await pictures.onDeleteColorImages(product);
      final Object? told = answer.response?.data;
      _leave(
          said: isAdd
              ? 'product_added_successfully'
              : told is Map && told['waiting_change'] != null
                  ? 'change_waits_buyers_see_it_as_it_was'
                  : 'product_updated_successfully');
      pictures.removeProductImage();
      emptyDigitalProductData();
    } else {
      ApiChecker.checkApi(answer,
          otherwise: getTranslated('product_add_failed', Get.context!));
    }
    _isLoading = false;
    notifyListeners();

    return isTaken;
  }

  void _leave({required String said}) {
    productCode.clear();
    barcode.clear();
    _titleControllerList.clear();
    _descriptionControllerList.clear();
    resetMetaSeoInfo();
    Navigator.pushAndRemoveUntil(
        Get.context!,
        MaterialPageRoute<void>(
            builder: (_) =>
                const ProductListMenuScreen(fromNotification: true)),
        (Route<dynamic> route) => false);
    showCustomSnackBarWidget(
        getTranslated(said, Get.context!),
        Get.context!,
        isError: false);
  }

  @override
  void dispose() {
    for (final TextEditingController field in <TextEditingController>[
      productCode,
      barcode,
      unitPriceController,
      discountController,
      shippingCostController,
      minimumOrderQuantityController,
      youtubeLinkController,
      maxSnippetController,
      maxImagePreviewController,
    ]) {
      field.dispose();
    }
    super.dispose();
  }
}
