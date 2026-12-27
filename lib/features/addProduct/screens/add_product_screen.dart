import 'package:syriacosmeticsmanger/features/media_guidance/media_guidance_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_select_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/image_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/add_product_foot_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_names_field_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_photo_tile_widget.dart';
import 'package:syriacosmeticsmanger/features/ai/widgets/ai_fill_button_widget.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/common/controller/tutorial_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_image_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_tax_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/digital_product_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/variation_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/add_product_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/edt_product_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/product_general_info_data_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/add_product_section_widget.dart';
import 'package:syriacosmeticsmanger/features/ai/controllers/ai_controller.dart';
import 'package:syriacosmeticsmanger/features/ai/widgets/ai_generator_bottom_sheet.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/category_controller.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/localization/served_words.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/digital_product_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/select_category_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/title_and_description_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';

class AddProductScreen extends StatefulWidget {
  final Product? product;
  final AddProductModel? addProduct;
  final EditProductModel? editProduct;
  final bool fromHome;
  final Function(int) onTabChanged;
  const AddProductScreen({super.key, this.product,  this.addProduct, this.editProduct,  this.fromHome = false, required this.onTabChanged});
  @override
  AddProductScreenState createState() => AddProductScreenState();
}

class AddProductScreenState extends State<AddProductScreen> with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  TabController? _tabController;

  int? length;
  late bool _update;
  int cat=0, subCat=0, subSubCat=0, unit=0, brand=0;
  String? unitValue = '';
  List<String> titleList = [];
  List<String> descriptionList = [];
  List<String> authors = [];
  List<String> publishingHouses = [];
  final List<String> deliveryTypeList = ['ready_after_sell', 'ready_product'];
  bool _isNamingPeople = false;
  final ScrollController _scrollController = ScrollController();
  List<int?> brandIds = [-1, 0];


  Future<void> _load() async {
    Provider.of<CategoryController>(context, listen: false).resetCategory();
    String languageCode = LocalizationController.apiLanguageCode(context);
    Provider.of<AddProductTaxController>(Get.context!,listen: false).getTaxVatList();
    await Provider.of<SplashController>(Get.context!, listen: false).getColorList();
    await Provider.of<VariationController>(Get.context!,listen: false).getAttributeList(Get.context!, widget.product, languageCode);
    await Provider.of<CategoryController>(Get.context!,listen: false).getCategoryList(Get.context!,widget.product, languageCode);
    await Provider.of<ProductController>(Get.context!,listen: false).getBrandList(Get.context!, languageCode);
    if(_update && widget.product?.brandId == null) {
      Provider.of<ProductController>(Get.context!,listen: false).setBrandIndex(1, false);
    } else if(!_update) {
      Provider.of<ProductController>(Get.context!,listen: false).setBrandIndex(0, false);
    }
  }


  ProductGeneralInfoData getCurrentFormData() {
    CategoryController categoryController = Provider.of<CategoryController>(context, listen: false);
    ProductController productController = Provider.of<ProductController>(context, listen: false);
    AddProductController resProvider = Provider.of<AddProductController>(context, listen: false);

    return ProductGeneralInfoData(
      categoryId: categoryController.categoryIndex != 0 ? categoryController.categoryList![categoryController.categoryIndex!-1].id.toString() : '-1',
      subCategoryId: categoryController.subCategoryIndex != 0
          ? categoryController.subCategoryList![categoryController.subCategoryIndex!-1].id.toString()
          : "-1",
      subSubCategoryId: (categoryController.subSubCategoryIndex != 0 && categoryController.subSubCategoryIndex! != -1)
          ? categoryController.subSubCategoryList![categoryController.subSubCategoryIndex!-1].id.toString()
          : "-1",
      brandId: Provider.of<SplashController>(Get.context!, listen: false).configModel!.brandSetting == "1" && resProvider.productTypeIndex != 1
          ? brandIds[productController.brandIndex!].toString()
          : null,
      unit: (resProvider.unitValue != null && resProvider.unitValue!.isNotEmpty)
          ? resProvider.unitValue
          : unitValue,
      product: widget.product,
      addProduct: widget.addProduct,
      title: resProvider.titleControllerList[0].text.trim(),
      description: resProvider.descriptionControllerList[0].text.trim(),
    );
  }

  @override
  void initState() {
    super.initState();
    _update = widget.product != null;

    AddProductController addProductController = Provider.of<AddProductController>(context,listen: false);

    Provider.of<AddProductImageController>(context,listen: false).colorImageObject = [];
    Provider.of<AddProductImageController>(context,listen: false).productReturnImageList = [];

    _tabController = TabController(length: Provider.of<SplashController>(context,listen: false).configModel!.languageList!.length,
        initialIndex: 0,vsync: this);
    _tabController?.addListener((){
    });

    Provider.of<CategoryController>(context,listen: false).removeCategory();
    Provider.of<AddProductController>(context,listen: false).setSelectedPageIndex(0, isUpdate: false);

    length = Provider.of<SplashController>(context,listen: false).configModel!.languageList!.length;
    Provider.of<VariationController>(context, listen: false).initColorCode();
    if(widget.product != null) {
      unitValue = widget.product!.unit;
      unitValue = widget.product!.unit;
      Provider.of<AddProductController>(context,listen: false).productCode.text = widget.product!.code ?? '123456';
      Provider.of<AddProductController>(context,listen: false).getEditProduct(context, widget.product!.id);
      Provider.of<AddProductController>(context,listen: false).setValueForUnit(widget.product!.unit.toString()) ;
      Provider.of<AddProductController>(context,listen: false).setProductTypeIndex(widget.product!.productType == "physical" ? 0 : 1, false);
      Provider.of<DigitalProductController>(context,listen: false).setDigitalProductTypeIndex(widget.product!.digitalProductType == "ready_after_sell"? 0 : 1, false);
      if(widget.product!.productType == 'digital') {
        Provider.of<DigitalProductController>(context,listen: false).setAuthorPublishingData(widget.product!);
      }
      Provider.of<SplashController>(context,listen: false).getColorList();
      _loadData();
      addProductController.youtubeLinkController.text = widget.product?.videoUrl ?? '';
    }else{
      Provider.of<AddProductController>(context,listen: false).productCode.text = _generateSKU();
      Provider.of<AddProductController>(context,listen: false).setValueForUnit('select_unit') ;
      Provider.of<VariationController>(context, listen: false).setCurrentStock('1');
      Provider.of<AddProductController>(context,listen: false).getTitleAndDescriptionList(Provider.of<SplashController>(context,listen: false).configModel!.languageList!, null);
      Provider.of<AddProductController>(context,listen: false).emptyDigitalProductData();
      Provider.of<AddProductImageController>(context,listen: false).removeProductImage();
    }

    _load();

    if(Provider.of<DigitalProductController>(context, listen: false).authorsList!.isNotEmpty) {
      for (var author in Provider.of<DigitalProductController>(context, listen: false).authorsList!) {
        authors.add(author.name!);
      }
    }

    if(Provider.of<DigitalProductController>(context, listen: false).publishingHouseList!.isNotEmpty) {
      for (var author in Provider.of<DigitalProductController>(context, listen: false).publishingHouseList!) {
        publishingHouses.add(author.name!);
      }
    }
    Provider.of<AiController>(Get.context!,listen: false).setRequestType(false, willUpdate: false);
    Provider.of<TutorialController>(Get.context!,listen: false).setVisibility(false, isUpdate: false);

    if(Provider.of<SplashController>(context,listen: false).configModel?.isAiFeatureActive == 1) {
      Provider.of<AiController>(Get.context!,listen: false).generateLimitCheck();
    }
  }

  Future<void> _loadData() async {
    String languageCode = LocalizationController.apiLanguageCode(context);

    await Provider.of<VariationController>(context,listen: false).getAttributeList(context, widget.product, languageCode);
    Provider.of<VariationController>(Get.context!, listen: false).generateVariantTypes(Get.context!, widget.product);
    _callGetImages();
  }

  Future<void> _callGetImages() async {
    Future.delayed(const Duration(milliseconds: 800), () async {
      Provider.of<AddProductImageController>(Get.context!,listen: false).getProductImage(widget.product!.id.toString(), isStorePreviousImage: true, isUpdate: true);
    });
  }




  @override
  bool get wantKeepAlive => true;

  bool get _isPhysical => Provider.of<AddProductController>(context, listen: false).productTypeIndex != 1;

  void _askTheAssistant() {
    showLavkooSheet<void>(
      context,
      (BuildContext context) => AiGeneratorBottomSheet(
        languageList: Provider.of<SplashController>(context, listen: false).configModel?.languageList,
        tabController: _tabController,
        nameControllerList: Provider.of<AddProductController>(context, listen: false).titleControllerList,
        descriptionControllerList: Provider.of<AddProductController>(context, listen: false).descriptionControllerList,
      ),
    );
  }

  void _goOn(AddProductController resProvider) {
    final bool isValidate = resProvider.validateGeneralInfo(
      context,
      categoryController: Provider.of<CategoryController>(context, listen: false),
      imageController: Provider.of<AddProductImageController>(context, listen: false),
      existingProduct: widget.product,
      youtubeLink: resProvider.youtubeLinkController.text,
    );

    if (isValidate) {
      for (TextEditingController textEditingController in resProvider.titleControllerList) {
        titleList.add(textEditingController.text.trim());
      }
      resProvider.setSelectedPageIndex(1, isUpdate: true);
      widget.onTabChanged(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final bool isTypingAName = _isNamingPeople && MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      body: Consumer2<VariationController, AddProductController>(
        builder: (context, variationController, resProvider, _) {
          if (widget.product != null && resProvider.editProduct == null || variationController.isLoading) {
            return const SingleChildScrollView(
              physics: NeverScrollableScrollPhysics(),
              child: LavkooBonesWidget(height: 210, count: 4, padding: EdgeInsets.symmetric(horizontal: 16)),
            );
          }
          if (length == null) return const SizedBox();

          return Column(children: [
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.only(top: 4, bottom: 16),
                child: Column(children: [
                  if (AiFillButtonWidget.isOffered(context)) _assistant(context),
                  _words(context, resProvider),
                  _pictures(context),
                  _whereItBelongs(context, resProvider),
                  _video(context, resProvider),
                ]),
              ),
            ),
            if (!isTypingAName)
              Consumer2<CategoryController, AiController>(
                builder: (context, categoryController, aiController, _) => AddProductFootWidget(
                  actionText: getTranslated('next', context)!,
                  isBusy: resProvider.isLoading,
                  isAiAtWork: aiController.addProductSetupLoading,
                  onAction: categoryController.categoryList == null ? null : () => _goOn(resProvider),
                ),
              ),
          ]);
        },
      ),
    );
  }

  Widget _assistant(BuildContext context) {
    return LavkooNoticeWidget(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      icon: Icons.auto_awesome_rounded,
      color: LavkooPalette.of(context).primary,
      title: getTranslated('assistant_fills_the_form', context)!,
      action: OutlinedButton(
        onPressed: _askTheAssistant,
        child: Text(getTranslated('assistant_start', context)!),
      ),
      child: Text(getTranslated('assistant_fills_the_form_note', context)!),
    );
  }

  Widget _words(BuildContext context, AddProductController resProvider) {
    final List<Language> languages = Provider.of<SplashController>(context, listen: false).configModel!.languageList!;

    return Consumer<AiController>(
      builder: (context, aiController, _) => AddProductSectionWidget(
        index: 1,
        title: getTranslated('basic_info', context)!,
        subTitle: getTranslated('here_you_can_setup_the_product', context)!,
        isAiGenerating: aiController.titleLoading || aiController.descLoading,
        childrens: [
          AnimatedBuilder(
            animation: _tabController!,
            builder: (BuildContext context, _) => Column(children: [
              if (languages.length > 1)
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: LavkooChoicesWidget<int>(
                      padding: EdgeInsets.zero,
                      choices: {for (final (int place, Language language) in languages.indexed) place: ServedWords.ofLanguage(language.name!, context)},
                      chosen: _tabController!.index,
                      onChosen: (int place) => _tabController!.index = place,
                    ),
                  ),
                ),
              TitleAndDescriptionWidget(
                key: ValueKey<int>(_tabController!.index),
                resProvider: resProvider,
                index: _tabController!.index,
                langCode: languages[_tabController!.index].code ?? 'en',
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _pictures(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle name = robotoMedium.copyWith(fontSize: 14, color: palette.text);
    final TextStyle note = robotoRegular.copyWith(fontSize: 12.5, height: 1.5, color: palette.mutedText);

    return Consumer<AddProductImageController>(
      builder: (context, images, _) {
        final String kept = widget.product?.thumbnailFullUrl?.path ?? '';

        return AddProductSectionWidget(
          index: 2,
          title: getTranslated('product_pictures', context)!,
          childrens: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                width: 118,
                child: ProductPhotoTileWidget(
                  label: getTranslated('click_to_add', context)!,
                  picture: images.selectedLogoFile != null
                      ? Image.file(File(images.selectedLogoFile!.path), fit: BoxFit.cover)
                      : kept.isNotEmpty
                          ? CustomImageWidget(image: kept, fit: BoxFit.cover)
                          : null,
                  onPick: () => images.pickImage(true, false, false, null, isAddProduct: widget.product == null),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text.rich(TextSpan(children: [
                    TextSpan(text: getTranslated('upload_thumbnail', context)!),
                    TextSpan(text: ' *', style: TextStyle(color: palette.error)),
                  ]), style: name),
                  const SizedBox(height: 4),
                  Text(getTranslated('thumbnail_note', context)!, style: note),
                  MediaGuidanceWidget(of: 'product', otherwise: '${getTranslated('jpg_png_less_then_1_mb', context) ?? ''} ${getTranslated('ratio_1_1', context) ?? ''}', style: note),
                ]),
              ),
            ]),
            const SizedBox(height: 18),

            Text(getTranslated('additional_product_images', context)!, style: name),
            const SizedBox(height: 2),
            Text(getTranslated('upload_any_additional_images_for', context)!, style: note),
            MediaGuidanceWidget(of: 'product', style: note),
            const SizedBox(height: 10),
            ProductPhotosWidget(children: [
              if (_update)
                for (final String picture in images.imagesWithoutColor)
                  ProductPhotoTileWidget(
                    label: '',
                    picture: CustomImageWidget(image: picture, fit: BoxFit.cover),
                    onPick: () {},
                    onRemove: () => images.deleteProductImage('${widget.product?.id}', _getFilenameFromFullImagePath(picture), null),
                  ),
              for (final (int place, ImageModel picture) in images.withoutColor.indexed)
                ProductPhotoTileWidget(
                  label: '',
                  picture: Image.file(File(picture.image!.path), fit: BoxFit.cover),
                  onPick: () {},
                  onRemove: () => images.removeImage(place, false),
                ),
              ProductPhotoTileWidget(
                label: getTranslated('click_to_add', context)!,
                onPick: () => images.pickImage(false, false, false, null),
              ),
            ]),
          ],
        );
      },
    );
  }

  Widget _whereItBelongs(BuildContext context, AddProductController resProvider) {
    final SplashController splash = Provider.of<SplashController>(context, listen: false);

    return Consumer<AiController>(
      builder: (context, aiController, _) => AddProductSectionWidget(
        index: 3,
        title: getTranslated('general_setup', context)!,
        subTitle: getTranslated('here_you_can_set_up_the_foundational_details', context)!,
        isAiGenerating: aiController.generalSetupLoading,
        aiWidget: AiFillButtonWidget(
          isBusy: aiController.generalSetupLoading,
          about: getTranslated('general_setup', context),
          onTap: () => _fillTheSetup(resProvider),
        ),
        childrens: [
          if (splash.configModel!.digitalProductSetting == "1")
            DigitalProductWidget(resProvider: resProvider, product: widget.product),

          SelectCategoryWidget(product: widget.product),

          if (splash.configModel?.brandSetting == "1" && _isPhysical)
            Padding(padding: const EdgeInsets.only(bottom: 14), child: _brand(context)),

          if (_isPhysical)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: LavkooSelectWidget<String>(
                label: getTranslated('unit', context)!,
                isRequired: true,
                placeholder: getTranslated('select_unit', context)!,
                options: {
                  for (final String value in splash.configModel!.unit!) value: ServedWords.ofUnit(value, context),
                  if (!<String?>[null, 'select_unit', 'null'].contains(resProvider.unitValue)) resProvider.unitValue!: ServedWords.ofUnit(resProvider.unitValue!, context),
                },
                chosen: resProvider.unitValue,
                onChosen: (String value) {
                  unitValue = value;
                  setState(() => resProvider.setValueForUnit(value));
                },
              ),
            ),

          CustomTextFieldWidget(
            formProduct: true,
            required: true,
            border: true,
            controller: resProvider.productCode,
            textInputAction: TextInputAction.next,
            textInputType: TextInputType.text,
            isAmount: false,
            hintText: getTranslated('product_code_sku', context)!,
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: () => resProvider.productCode.text = _generateSKU(),
              icon: const Icon(Icons.autorenew_rounded, size: 18),
              label: Text(getTranslated('generate_code', context)!),
            ),
          ),

          if (!_isPhysical) _digital(context),
        ],
      ),
    );
  }

  void _fillTheSetup(AddProductController resProvider) {
    final int language = _tabController?.index ?? 0;

    if (resProvider.titleControllerList[language].text.isEmpty) {
      showCustomSnackBarWidget('${getTranslated('product_name_required', context)}', context);
    } else if (resProvider.descriptionControllerList[language].text.isEmpty) {
      showCustomSnackBarWidget('${getTranslated('product_description_required', context)}', context);
    } else {
      resProvider.generateAndSetOtherData(
        title: resProvider.titleControllerList[language].text.trim(),
        description: resProvider.descriptionControllerList[language].text.trim(),
        langCode: Provider.of<SplashController>(context, listen: false).configModel?.languageList?[language].code ?? 'en',
      );
    }
  }

  Widget _brand(BuildContext context) {
    return Consumer<ProductController>(
      builder: (context, productController, _) {
        brandIds = [-1, 0, ...?productController.brandList?.map((brand) => brand.id)];
        if (productController.brandList != null && _update && widget.product!.brandId != null && brand == 0) {
          productController.setBrandIndex(brandIds.indexOf(widget.product!.brandId), false);
          brand++;
        }

        return LavkooSelectWidget<int>(
          label: getTranslated('brand', context)!,
          placeholder: getTranslated('select_brand', context)!,
          options: {
            for (int place = 0; place < brandIds.length; place++)
              place: switch (place) {
                0 => getTranslated('select_brand', context)!,
                1 => getTranslated('no_brand', context)!,
                _ => productController.brandList![place - 2].name!,
              },
          },
          chosen: productController.brandIndex,
          onChosen: (int place) => productController.setBrandIndex(place, true),
        );
      },
    );
  }

  Widget _digital(BuildContext context) {
    // A little further up, so that the known names have room under the field.
    void onFocus(bool isIn) {
      setState(() => _isNamingPeople = isIn);
      if (isIn) _scrollController.jumpTo(_scrollController.offset + 20);
    }

    return Consumer<DigitalProductController>(
      builder: (context, digitalProductController, _) => Column(children: [
        const SizedBox(height: 8),
        ProductNamesFieldWidget(
          label: getTranslated('author_creator_artist', context)!,
          known: authors,
          names: digitalProductController.selectedAuthors!,
          onAdded: digitalProductController.addAuthor,
          onRemoved: digitalProductController.removeAuthor,
          onFocus: onFocus,
        ),
        const SizedBox(height: 14),
        ProductNamesFieldWidget(
          label: getTranslated('publishing_house', context)!,
          known: publishingHouses,
          names: digitalProductController.selectedPublishingHouse!,
          onAdded: digitalProductController.addPublishingHouse,
          onRemoved: digitalProductController.removePublishingHouse,
          onFocus: onFocus,
        ),
        const SizedBox(height: 14),
        LavkooSelectWidget<String>(
          label: getTranslated('delivery_type', context)!,
          options: {for (final String value in deliveryTypeList) value: getTranslated(value, context)!},
          chosen: digitalProductController.digitalProductTypeIndex == 0 ? 'ready_after_sell' : 'ready_product',
          onChosen: (String value) => digitalProductController.setDigitalProductTypeIndex(value == 'ready_after_sell' ? 0 : 1, true),
        ),
      ]),
    );
  }

  Widget _video(BuildContext context, AddProductController resProvider) {
    return AddProductSectionWidget(
      index: 4,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      title: getTranslated('product_video_link', context)!,
      subTitle: getTranslated('add_the_youtube_video_link_here', context)!,
      childrens: [
        CustomTextFieldWidget(
          border: true,
          maxLine: 1,
          textInputType: TextInputType.text,
          controller: resProvider.youtubeLinkController,
          textInputAction: TextInputAction.done,
          hintText: getTranslated('youtube_video_link', context)!,
        ),
      ],
    );
  }

  String _generateSKU() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    String sku = '';

    for (int i = 0; i < 6; i++) {
      sku += chars[random.nextInt(chars.length)];
    }
    return sku;
  }

  String _getFilenameFromFullImagePath(String url) {
    final regex = RegExp(r'([^/]+)$');
    final match = regex.firstMatch(url);
    return match?.group(1) ?? '';
  }


}


extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}