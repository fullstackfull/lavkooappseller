import 'package:autocomplete_textfield/autocomplete_textfield.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_select_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_field_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/attribute_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/add_product_foot_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_file_tile_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_names_field_widget.dart';
import 'package:syriacosmeticsmanger/features/ai/widgets/ai_fill_button_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/attribute_view_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/discount_text_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_image_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_tax_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/digital_product_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/variation_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/add_product_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/product_general_info_data_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/tax_vat_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/add_product_section_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/color_variation_image_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/digital_product_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/upload_preview_file_widget.dart';
import 'package:syriacosmeticsmanger/features/ai/controllers/ai_controller.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/category_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import '../../auth/controllers/auth_controller.dart';

class AddProductNextScreen extends StatefulWidget {
  final ValueChanged<bool>? isSelected;
  final Product? product;
  final String? categoryId;
  final String? subCategoryId;
  final String? subSubCategoryId;
  final String? brandId;
  final AddProductModel? addProduct;
  final String? unit;
  final String? title;
  final String? description;
  final Function(int) onTabChanged;

  const AddProductNextScreen(
      {super.key,
      this.isSelected,
      required this.product,
      required this.addProduct,
      this.categoryId,
      this.subCategoryId,
      this.subSubCategoryId,
      this.brandId,
      this.unit,
      this.title,
      this.description,
      required this.onTabChanged});

  @override
  AddProductNextScreenState createState() => AddProductNextScreenState();
}

class AddProductNextScreenState extends State<AddProductNextScreen>
    with AutomaticKeepAliveClientMixin {
  bool isSelected = false;
  final FocusNode _discountNode = FocusNode();
  final FocusNode _shippingCostNode = FocusNode();
  final FocusNode _unitPriceNode = FocusNode();
  final FocusNode _totalQuantityNode = FocusNode();
  final FocusNode _minimumOrderQuantityNode = FocusNode();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _taxController = TextEditingController();
  final TextEditingController _colorVariationController =
      TextEditingController();

  final digitalProductController =
      Provider.of<DigitalProductController>(Get.context!, listen: false);
  final resProvider =
      Provider.of<AddProductController>(Get.context!, listen: false);

  AutoCompleteTextField? searchTextField;
  GlobalKey<AutoCompleteTextFieldState<String>> key = GlobalKey();
  SimpleAutoCompleteTextField? textField;
  bool showWhichErrorText = false;
  late bool _update;
  Product? _product;
  String? thumbnailImage = '', metaImage = '';
  List<String?>? productImage = [];
  int counter = 0, total = 0;
  int addColor = 0;
  int cat = 0, subCat = 0, subSubCat = 0, unit = 0, brand = 0;

  List<String> taxModelList = ['include', 'exclude'];

  Future<void> _load() async {
    LocalizationController.apiLanguageCode(context);
  }

  @override
  void dispose() {
    _colorVariationController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    Provider.of<AddProductImageController>(context, listen: false)
        .colorImageObject = [];
    Provider.of<AddProductImageController>(context, listen: false)
        .productReturnImageList = [];
    _product = widget.product;
    _update = widget.product != null;
    _taxController.text = '0';
    _discountController.text = '0';
    resProvider.shippingCostController.text = '0';
    resProvider.minimumOrderQuantityController.text = '1';
    _loadData();
    if (_update) {
      _asyncMethod();
      resProvider.unitPriceController.text =
          PriceConverter.convertPriceWithoutSymbol(context, _product!.unitPrice,
              money: _product!.money);
      _taxController.text = _product!.tax.toString();
      Provider.of<VariationController>(context, listen: false)
          .setCurrentStock(_product!.currentStock.toString());
      resProvider.shippingCostController.text =
          PriceConverter.convertPriceWithoutSymbol(
              context, _product!.shippingCost,
              money: _product!.money);
      resProvider.minimumOrderQuantityController.text =
          _product!.minimumOrderQty.toString();
      Provider.of<AddProductController>(context, listen: false)
          .setDiscountTypeIndex(
              _product!.discountType == 'percent' ? 0 : 1, false);
      _discountController.text = _product!.discountType == 'percent'
          ? _product!.discount.toString()
          : PriceConverter.convertPriceWithoutSymbol(
              context, _product!.discount,
              money: _product!.money);
      thumbnailImage = _product!.thumbnail;
      metaImage = _product!.metaImage;
      productImage = _product!.images;
      Provider.of<AddProductController>(context, listen: false)
          .setTaxTypeIndex(_product!.taxModel == 'include' ? 0 : 1, false);
      Provider.of<AddProductTaxController>(Get.context!, listen: false)
          .setProductVatTax(_product?.taxVats);
      if ((widget.product?.variation != null &&
              widget.product!.variation!.isNotEmpty) ||
          (widget.product?.digitalVariation != null &&
              widget.product!.digitalVariation!.isNotEmpty) ||
          (widget.product!.colors != null &&
              widget.product!.colors!.isNotEmpty)) {
        Provider.of<AddProductController>(context, listen: false)
            .setIsAttributeActive(true, notify: false);
      }
    } else {
      VariationController variationController =
          Provider.of<VariationController>(Get.context!, listen: false);

      _product = Product();
      resProvider.unitPriceController.text = '0';
      resProvider.discountController.text = '0';
      _discountController.text = '0';
      variationController.totalQuantityController.text = '1';
      resProvider.minimumOrderQuantityController.text = '1';
      resProvider.shippingCostController.text = '0';
    }
    super.initState();
  }

  @override
  bool get wantKeepAlive => true;

  Future<void> _loadData() async {
    await _load();
    if (Provider.of<AiController>(Get.context!, listen: false)
        .requestTypeImage) {
      Provider.of<AiController>(Get.context!, listen: false)
          .setNextProductNextScreen(true);

      await Future.delayed(const Duration(milliseconds: 500));

      await Provider.of<AiController>(Get.context!, listen: false)
          .generatePricing(
              title: widget.title ?? '',
              langCode: widget.description ?? '',
              uniPriceController: resProvider.unitPriceController,
              discountController: _discountController,
              stockQuantityController:
                  Provider.of<VariationController>(Get.context!, listen: false)
                      .totalQuantityController,
              minQuantityController: resProvider.minimumOrderQuantityController,
              shippingCostController: resProvider.shippingCostController);

      await Provider.of<AiController>(Get.context!, listen: false)
          .generateVariationSetup(
              title: widget.title ?? '',
              description: widget.description ?? '',
              product: widget.product);
      Provider.of<AiController>(Get.context!, listen: false)
          .setNextProductNextScreen(false);
      showCustomSnackBarWidget(
          getTranslated('tap_next_to_automatically_generate', Get.context!),
          Get.context!,
          sanckBarType: SnackBarType.warning);
    }
  }

  Future<void> _asyncMethod() async {
    Future.delayed(const Duration(milliseconds: 800), () async {
      Provider.of<AddProductImageController>(Get.context!, listen: false)
          .getProductImage(widget.product!.id.toString(),
              isStorePreviousImage: true);
    });
  }

  ProductCombinedData getCurrentFormData() {
    final resProvider =
        Provider.of<AddProductController>(context, listen: false);
    final categoryController =
        Provider.of<CategoryController>(context, listen: false);
    final String titleValue = resProvider.titleControllerList[0].text.trim();
    final String descriptionValue =
        resProvider.descriptionControllerList[0].text.trim();
    String unitPrice = resProvider.unitPriceController.text.trim();
    String currentStock =
        Provider.of<VariationController>(context, listen: false)
            .totalQuantityController
            .text
            .trim();
    List<int?> taxIds =
        Provider.of<AddProductTaxController>(Get.context!, listen: false)
            .selectedTaxList
            .map((tax) => tax.id)
            .toList();
    String discount = _discountController.text.trim();
    String shipping = resProvider.shippingCostController.text.trim();

    return ProductCombinedData(
      categoryId: categoryController.categoryIndex != 0
          ? categoryController
              .categoryList![categoryController.categoryIndex! - 1].id
              .toString()
          : '-1',
      subCategoryId: categoryController.subCategoryIndex != 0
          ? categoryController
              .subCategoryList![categoryController.subCategoryIndex! - 1].id
              .toString()
          : "-1",
      subSubCategoryId: (categoryController.subSubCategoryIndex != 0 &&
              categoryController.subSubCategoryIndex! != -1)
          ? categoryController
              .subSubCategoryList![categoryController.subSubCategoryIndex! - 1]
              .id
              .toString()
          : "-1",
      brandId: widget.brandId,
      unit: (resProvider.unitValue != null && resProvider.unitValue!.isNotEmpty)
          ? resProvider.unitValue
          : widget.unit,
      title: titleValue,
      description: descriptionValue,
      product: widget.product,
      addProduct: widget.addProduct,
      unitPrice: unitPrice,
      discount: discount,
      currentStock: currentStock,
      minimumOrderQuantity: resProvider.minimumOrderQuantityController.text,
      tax: taxIds,
      shippingCost: shipping,
      isSelected: widget.isSelected,
    );
  }

  bool _isDescribed() {
    if (widget.title == null) {
      showCustomSnackBarWidget(
          '${getTranslated('product_name_required', context)}', context);
      return false;
    }
    if (widget.description == null) {
      showCustomSnackBarWidget(
          '${getTranslated('product_description_required', context)}', context);
      return false;
    }
    return true;
  }

  void _goBack() {
    widget.onTabChanged(0);
    resProvider.setSelectedPageIndex(0, isUpdate: true);
  }

  void _goOn() {
    final variationController =
        Provider.of<VariationController>(context, listen: false);

    final bool isValid = resProvider.validateVariations(
      context,
      digitalProductController: digitalProductController,
      variationController: variationController,
      taxController: Provider.of<AddProductTaxController>(context, listen: false),
      imageController:
          Provider.of<AddProductImageController>(context, listen: false),
      configModel:
          Provider.of<SplashController>(context, listen: false).configModel,
      unitPrice: resProvider.unitPriceController.text.trim(),
      currentStock: variationController.totalQuantityController.text.trim(),
      orderQuantity: resProvider.minimumOrderQuantityController.text.trim(),
      shippingCost: resProvider.shippingCostController.text.trim(),
      isUpdate: widget.product != null,
    );
    if (!isValid) return;

    if (resProvider.productTypeIndex == 1 &&
        digitalProductController.digitalProductTypeIndex == 1 &&
        digitalProductController.selectedFileForImport != null &&
        digitalProductController.selectedDigitalVariation.isEmpty) {
      digitalProductController.uploadDigitalProduct(
          Provider.of<AuthController>(context, listen: false).getUserToken());
    }
    resProvider.setSelectedPageIndex(2, isUpdate: true);
    widget.onTabChanged(2);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return PopScope(
      canPop: Navigator.canPop(context),
      onPopInvokedWithResult: (didPop, result) async {
        Provider.of<AddProductController>(context, listen: false)
            .setSelectedPageIndex(0, isUpdate: true);
      },
      child: Scaffold(
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Column(children: [
            Expanded(
              child: Consumer4<VariationController, AddProductController,
                  CategoryController, DigitalProductController>(
                builder: (context, variationController, resProvider,
                    categoryController, digitalProductController, _) {
                  final bool isReady =
                      (variationController.attributeList?.isNotEmpty ??
                              false) &&
                          categoryController.categoryList != null &&
                          Provider.of<SplashController>(context, listen: false)
                                  .colorList !=
                              null;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.only(top: 4, bottom: 4),
                    child: isReady
                        ? _groups(context, variationController, resProvider,
                            digitalProductController)
                        : const LavkooBonesWidget(
                            height: 210,
                            count: 3,
                            padding: EdgeInsets.symmetric(horizontal: 16)),
                  );
                },
              ),
            ),
            Consumer2<AiController, AddProductController>(
              builder: (context, aiController, resProvider, _) =>
                  AddProductFootWidget(
                actionText: getTranslated('next', context)!,
                isBusy: resProvider.isLoading,
                isAiAtWork: aiController.addProductNextScreenLoading,
                onBack: _goBack,
                onAction: _goOn,
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _groups(
      BuildContext context,
      VariationController variationController,
      AddProductController resProvider,
      DigitalProductController digitalProductController) {
    final AttributeModel colours = variationController.attributeList!.first;
    final bool isPhysical = resProvider.productTypeIndex == 0;
    final bool isDigital = resProvider.productTypeIndex == 1;
    final bool hasDigitalVariations = isDigital && resProvider.isAttributeActive;

    return Column(children: [
      _price(context, resProvider, isPhysical),
      if (isPhysical) _stock(context, variationController, resProvider),
      _variations(context, variationController, resProvider),
      if (variationController.variantTypeList.isNotEmpty)
        AttributePricingWidget(product: widget.product, colorOn: colours.active),
      if (colours.active && colours.variants.isNotEmpty)
        ColorVariationImageWidget(product: widget.product),
      if (hasDigitalVariations && digitalProductController.shouldShowUploadFile())
        _filesOfVariations(context, digitalProductController),
      if (Provider.of<SplashController>(context, listen: false)
                  .configModel!
                  .digitalProductSetting ==
              "1" &&
          digitalProductController.selectedDigitalVariation.isEmpty)
        DigitalProductWidget(
            resProvider: resProvider,
            product: widget.product,
            fromAddProductNextScreen: true),
      if (isDigital) UploadPreviewFileWidget(product: widget.product),
    ]);
  }

  Widget _number({
    required String name,
    required TextEditingController controller,
    FocusNode? focusNode,
    FocusNode? nextNode,
    TextInputAction action = TextInputAction.next,
    bool isLocked = false,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: CustomTextFieldWidget(
          border: true,
          formProduct: true,
          isAmount: true,
          idDate: isLocked,
          controller: controller,
          focusNode: focusNode,
          nextNode: nextNode,
          textInputAction: action,
          textInputType: TextInputType.number,
          hintText: getTranslated(name, context)!,
        ),
      );

  Widget _price(BuildContext context, AddProductController resProvider,
      bool isPhysical) {
    final ConfigModel? configModel =
        Provider.of<SplashController>(Get.context!, listen: false).configModel;

    return Consumer<AiController>(
      builder: (context, aiController, _) => AddProductSectionWidget(
        index: 1,
        isAiGenerating: aiController.pricingLoading,
        title: getTranslated('pricing_and_others', context)!,
        subTitle: getTranslated('here_you_can_setup_the_price', context)!,
        aiWidget: AiFillButtonWidget(
          isBusy: aiController.pricingLoading,
          about: getTranslated('pricing_and_others', context),
          onTap: () {
            if (!_isDescribed()) return;
            aiController.generatePricing(
                title: widget.title ?? '',
                langCode: widget.description ?? '',
                uniPriceController: resProvider.unitPriceController,
                discountController: _discountController,
                stockQuantityController:
                    Provider.of<VariationController>(context, listen: false)
                        .totalQuantityController,
                minQuantityController:
                    resProvider.minimumOrderQuantityController,
                shippingCostController: resProvider.shippingCostController);
          },
        ),
        childrens: [
          _number(
              name: 'unit_price',
              controller: resProvider.unitPriceController,
              focusNode: _unitPriceNode,
              action: TextInputAction.done),
          ProductDiscountTextFieldWidget(
            formProduct: true,
            focusNode: _discountNode,
            nextNode: _shippingCostNode,
            border: true,
            focusBorder: true,
            controller: _discountController,
            textInputAction: TextInputAction.next,
            textInputType: TextInputType.number,
            isAmount: true,
            hintText: getTranslated('discount_amount', context)!,
            isPassword: false,
            currencyMark:
                PriceConverter.currencyMark(context, money: _product?.money),
            isDiscountAmount: resProvider.discountTypeIndex != 0,
            onDiscountTypeChanged: (String? value) => resProvider
                .setDiscountTypeIndex(value == 'percent' ? 0 : 1, true),
          ),
          if (configModel?.systemTaxType == 'product_wise' &&
              configModel?.systemTaxIncludeStatus == 0)
            Padding(padding: const EdgeInsets.only(top: 14), child: _tax()),
          if (!isPhysical)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: _number(
                  name: 'minimum_order_quantity',
                  controller: resProvider.minimumOrderQuantityController,
                  focusNode: _minimumOrderQuantityNode),
            ),
        ],
      ),
    );
  }

  Widget _tax() {
    return Consumer<AddProductTaxController>(
      builder: (context, taxes, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LavkooSelectWidget<TaxVatModel>(
              label: getTranslated('tax', context)!,
              placeholder: getTranslated('select_tax_rate', context)!,
              options: {
                for (final TaxVatModel tax in taxes.taxVatList)
                  tax:
                      '${tax.name} ${tax.id != 0 ? '(${tax.taxRate}%)' : ''}',
              },
              chosen: null,
              isTaken: taxes.isSelected,
              onChosen: (TaxVatModel value) {
                if (value.id != 0) {
                  taxes.addToSelectedTaxList(value);
                  return;
                }
                for (TaxVatModel tax in taxes.taxVatList) {
                  if (tax.id != 0 && !taxes.isSelected(tax)) {
                    taxes.addToSelectedTaxList(tax);
                  }
                }
              },
            ),
            if (taxes.selectedTaxList.isNotEmpty) ...[
              const SizedBox(height: 8),
              ProductChosenWidget(
                names: [
                  for (final TaxVatModel tax in taxes.selectedTaxList)
                    '${tax.name} (${tax.taxRate}%)',
                ],
                onRemoved: (int index) => taxes.removeToSelectedTaxList(
                    taxes.selectedTaxList[index], index),
              ),
            ],
          ]),
    );
  }

  Widget _stock(BuildContext context, VariationController variationController,
      AddProductController resProvider) {
    return Consumer<AiController>(
      builder: (context, aiController, _) => AddProductSectionWidget(
        index: 2,
        isAiGenerating: aiController.pricingLoading,
        title: getTranslated('stock_and_shipping', context)!,
        childrens: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: _number(
                  name: 'current_stock',
                  controller: variationController.totalQuantityController,
                  focusNode: _totalQuantityNode,
                  isLocked: variationController.variantTypeList.isNotEmpty),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _number(
                  name: 'minimum_order_quantity',
                  controller: resProvider.minimumOrderQuantityController,
                  focusNode: _minimumOrderQuantityNode),
            ),
          ]),
          if (variationController.variantTypeList.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(getTranslated('stock_is_the_sum_of_variations', context)!,
                  style: robotoRegular.copyWith(
                      fontSize: 12.5,
                      color: LavkooPalette.of(context).mutedText)),
            ),
          _number(
              name: 'shipping_cost',
              controller: resProvider.shippingCostController,
              focusNode: _shippingCostNode,
              nextNode: _totalQuantityNode),
          LavkooSwitchFieldWidget(
            title: getTranslated('shipping_cost_multiply', context)!,
            note: getTranslated('shipping_cost_multiply_note', context),
            value: resProvider.isMultiply,
            onChanged: (_) => resProvider.toggleMultiply(context),
          ),
        ],
      ),
    );
  }

  Widget _variations(
      BuildContext context,
      VariationController variationController,
      AddProductController resProvider) {
    return Consumer<AiController>(
      builder: (context, aiController, _) => AddProductSectionWidget(
        index: 3,
        isAiGenerating: aiController.variationLoading,
        title: getTranslated('variations', context)!,
        subTitle:
            getTranslated('enable_and_manage_different_variations', context)!,
        aiWidget: AiFillButtonWidget(
          isBusy: aiController.variationLoading,
          about: getTranslated('variations', context),
          onTap: () {
            if (!_isDescribed()) return;
            aiController.generateVariationSetup(
                title: widget.title ?? '',
                description: widget.description ?? '',
                product: widget.product);
          },
        ),
        button: Padding(
          padding: const EdgeInsetsDirectional.only(start: 8),
          child: Semantics(
            label: '${getTranslated('variations', context)}: ${getTranslated('statuss', context)}',
            child: Switch(
              value: resProvider.isAttributeActive,
              onChanged: (bool isActive) =>
                  resProvider.setIsAttributeActive(isActive, notify: true),
            ),
          ),
        ),
        childrens: !resProvider.isAttributeActive
            ? const []
            : resProvider.productTypeIndex == 0
                ? [
                    _colours(context, variationController),
                    const Divider(height: 32),
                    Text(getTranslated('other_attributes', context)!,
                        style: robotoMedium.copyWith(
                            fontSize: 14.5,
                            color: LavkooPalette.of(context).text)),
                    Text(
                        getTranslated('here_you_can_setup_the_product_attribute',
                            context)!,
                        style: robotoRegular.copyWith(
                            fontSize: 12.5,
                            height: 1.5,
                            color: LavkooPalette.of(context).mutedText)),
                    const SizedBox(height: 12),
                    AttributeViewWidget(
                        product: widget.product,
                        colorOn: variationController.attributeList![0].active),
                  ]
                : [_fileTypes(context)],
      ),
    );
  }

  static Color _paintOf(String? code) =>
      Color(int.parse("0xFF${code!.replaceAll('#', '')}"));

  Widget _colours(
      BuildContext context, VariationController variationController) {
    final AttributeModel colours = variationController.attributeList!.first;
    final List<ColorList> known =
        Provider.of<SplashController>(context, listen: false).colorList!;

    return Column(children: [
      LavkooSwitchFieldWidget(
        title: getTranslated('color', context)!,
        note: getTranslated('here_you_setup_color_wise_variations', context),
        value: colours.active,
        onChanged: (_) =>
            variationController.toggleAttribute(context, 0, widget.product),
      ),
      if (colours.active) ...[
        const SizedBox(height: 14),
        LavkooSelectWidget<int>(
          label: getTranslated('color', context)!,
          placeholder: getTranslated('type_color_name', context)!,
          options: {
            for (final (int place, ColorList colour) in known.indexed)
              place: colour.name!,
          },
          chosen: null,
          isTaken: (int place) => colours.variants.contains(known[place].name),
          leadingOf: (int place) => Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
                color: _paintOf(known[place].code),
                shape: BoxShape.circle,
                border: Border.all(color: LavkooPalette.of(context).border)),
          ),
          onChosen: (int place) {
            variationController.addVariant(
                context, 0, known[place].name, widget.product, true);
            variationController.addColorCode(known[place].code);
          },
        ),
        if (colours.variants.isNotEmpty) ...[
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ProductChosenWidget(
              names: [for (final String? name in colours.variants) name!],
              dotOf: (int index) =>
                  index < variationController.colorCodeList.length
                      ? _paintOf(variationController.colorCodeList[index])
                      : null,
              onRemoved: (int index) {
                variationController.removeVariant(
                    context, 0, index, widget.product);
                variationController.removeColorCode(index);
              },
            ),
          ),
        ],
      ],
    ]);
  }

  Widget _fileTypes(BuildContext context) {
    const List<String> digitalVariation = [
      'Audio',
      'Video',
      'Document',
      'Software'
    ];

    return Consumer<DigitalProductController>(
      builder: (context, digital, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LavkooSelectWidget<String>(
              label: getTranslated('select_file_type', context)!,
              options: {for (final String type in digitalVariation) type: type},
              chosen: null,
              onChosen: (String type) {
                if (digital.selectedDigitalVariation.contains(type)) {
                  showCustomSnackBarWidget(
                      getTranslated('filetype_already_exists', context),
                      context,
                      sanckBarType: SnackBarType.warning);
                } else {
                  digital.addDigitalProductVariation(type);
                }
              },
            ),
            const SizedBox(height: 6),
            Text(
                getTranslated('select_at_least_one_file_type_to_work', context)!,
                style: robotoRegular.copyWith(
                    fontSize: 12.5,
                    height: 1.5,
                    color: LavkooPalette.of(context).mutedText)),
            if (digital.selectedDigitalVariation.isNotEmpty) ...[
              const SizedBox(height: 8),
              ProductChosenWidget(
                names: [
                  for (final String? type in digital.selectedDigitalVariation)
                    type!,
                ],
                onRemoved: (int index) =>
                    digital.removeDigitalVariant(context, index),
              ),
            ],
            for (int index = 0;
                index < digital.selectedDigitalVariation.length;
                index++)
              _extensions(context, digital, index),
          ]),
    );
  }

  Widget _extensions(
      BuildContext context, DigitalProductController digital, int index) {
    void add(String extension) {
      if (digital.digitalVariationExtantion[index].contains(extension)) {
        showCustomSnackBarWidget(
            getTranslated('extension_already_exists', context), context,
            sanckBarType: SnackBarType.warning);
      } else if (extension.trim() != '') {
        digital.addExtension(index, extension);
      }
    }

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child:
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ProductAddFieldWidget(
          label:
              '${getTranslated('extension', context)!}: ${digital.selectedDigitalVariation[index]}',
          isRequired: true,
          controller: digital.extentionControllerList[index],
          onAdd: add,
        ),
        if (digital.digitalVariationExtantion[index].isNotEmpty) ...[
          const SizedBox(height: 8),
          ProductChosenWidget(
            names: [
              for (final String? extension
                  in digital.digitalVariationExtantion[index])
                extension!,
            ],
            onRemoved: (int place) => digital.removeExtension(index, place),
          ),
        ],
      ]),
    );
  }

  Widget _filesOfVariations(
      BuildContext context, DigitalProductController digital) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isReadyProduct = digital.digitalProductTypeIndex == 1;

    return AddProductSectionWidget(
      title: getTranslated('variation_wise_file_upload', context)!,
      childrens: [
        for (int index = 0;
            index < digital.selectedDigitalVariation.length;
            index++)
          for (int i = 0; i < digital.variationFileList[index].length; i++) ...[
            if (index > 0 || i > 0) const Divider(height: 28),
            Text(
                '${getTranslated('file', context)!}: ${digital.selectedDigitalVariation[index]}-${digital.digitalVariationExtantion[index][i]}',
                style: robotoMedium.copyWith(
                    fontSize: 14.5, color: palette.text)),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: CustomTextFieldWidget(
                  border: true,
                  formProduct: true,
                  controller:
                      digital.variationFileList[index][i].priceController,
                  textInputAction: TextInputAction.done,
                  textInputType: TextInputType.number,
                  isAmount: false,
                  hintText: getTranslated('price_s', context)!,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomTextFieldWidget(
                  border: true,
                  formProduct: true,
                  controller: digital.variationFileList[index][i].skuController,
                  textInputAction: TextInputAction.done,
                  textInputType: TextInputType.text,
                  isAmount: false,
                  hintText: getTranslated('sku', context)!,
                ),
              ),
            ]),
            if (isReadyProduct) ...[
              const SizedBox(height: 12),
              ProductFileTileWidget(
                label: getTranslated('file_upload', context)!,
                fileName: digital.variationFileList[index][i].fileName,
                isBusy: digital.variationFileList[index][i].fileName != null &&
                    digital.isDigitalVariationLoading[index][i],
                onPick: () => digital.pickFileForDigitalProduct(index, i),
                onRemove: () => _update
                    ? digital.deleteDigitalVariationFile(
                        _product!.id!, index, i)
                    : digital.removeFileForDigitalProduct(index, i),
              ),
            ],
          ],
      ],
    );
  }
}
