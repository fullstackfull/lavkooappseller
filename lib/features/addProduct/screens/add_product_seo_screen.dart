import 'package:syriacosmeticsmanger/features/media_guidance/media_guidance_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'dart:io';
import 'package:autocomplete_textfield/autocomplete_textfield.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/add_product_foot_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_names_field_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_photo_tile_widget.dart';
import 'package:syriacosmeticsmanger/features/ai/widgets/ai_fill_button_widget.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_image_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_tax_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/digital_product_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/variation_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/add_product_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/image_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/add_product_section_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/meta_seo_widget.dart';
import 'package:syriacosmeticsmanger/features/ai/controllers/ai_controller.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/category_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:textfield_tags/textfield_tags.dart';

class AddProductSeoScreen extends StatefulWidget {
  final ValueChanged<bool>? isSelected;
  final Product? product;
  final String? unitPrice;
  final String? discount;
  final String? currentStock;
  final String? minimumOrderQuantity;
  final List<int?>? tax;
  final String? shippingCost;
  final String? categoryId;
  final String? subCategoryId;
  final String? subSubCategoryId;
  final String? brandyId;
  final String? unit;
  final String? title;
  final String? description;
  final AddProductModel? addProduct;
  final Function(int) onTabChanged;

  const AddProductSeoScreen({
    super.key, this.isSelected, required this.product, required this.addProduct,
    this.unitPrice, this.tax, this.discount, this.currentStock, this.shippingCost, this.categoryId, this.subCategoryId,
    this.subSubCategoryId, this.brandyId, this.unit, this.minimumOrderQuantity, this.title, this.description, required this.onTabChanged
  });

  @override
  AddProductSeoScreenState createState() => AddProductSeoScreenState();
}

class AddProductSeoScreenState extends State<AddProductSeoScreen>  with AutomaticKeepAliveClientMixin {
  bool isSelected = false;
  final FocusNode _seoTitleNode = FocusNode();
  final FocusNode _seoDescriptionNode = FocusNode();
  final TextEditingController _seoTitleController = TextEditingController();
  final TextEditingController _seoDescriptionController = TextEditingController();
  final TextEditingController _youtubeLinkController = TextEditingController();
  AutoCompleteTextField? searchTextField;
  TextfieldTagsController? _controller;
  GlobalKey<AutoCompleteTextFieldState<String>> key = GlobalKey();
  SimpleAutoCompleteTextField? textField;
  bool showWhichErrorText = false;
  late bool _update;
  Product? _product;
  AddProductModel? _addProduct;
  String? thumbnailImage ='', metaImage ='';
  int counter = 0, total = 0;
  int addColor = 0;
  List<String> tagList = [];
  final categoryController = Provider.of<CategoryController>(Get.context!,listen: false);



  @override
  void dispose() {
    super.dispose();
    _controller!.dispose();
  }

  @override
  void initState() {
    super.initState();
    _product = widget.product;
    _update = widget.product != null;
    _addProduct = widget.addProduct;
    if(_update) {
      if(_product!.tags != null) {
        for(int i = 0; i< _product!.tags!.length; i++){
          tagList.add(_product!.tags![i].tag!);
        }
      }
      _seoTitleController.text = _product!.metaSeoInfo != null ? _product!.metaSeoInfo?.metaTitle ?? '' : _product!.metaTitle ?? '' ;
      _seoDescriptionController.text = _product!.metaSeoInfo != null ? _product!.metaSeoInfo?.metaDescription ?? '' : _product!.metaDescription ?? '';
      thumbnailImage = _product!.thumbnail;
      metaImage = _product!.metaImage;
      _youtubeLinkController.text = _product?.videoUrl ?? '';


      if(_product?.imagesFullUrl != null) {
        List<Map<String, dynamic>>? productImages = [];
        for(int i = 0; i< _product!.imagesFullUrl!.length; i++){
          productImages.add({
            "image_name" : _product?.imagesFullUrl?[i].key ?? '',
            "storage" : null,
          });
        }
        // Provider.of<AddProductController>(context,listen: false).productReturnImage = productImages;
      }
    }else {
      AddProductController addProductController = Provider.of<AddProductController>(context,listen: false);
      _seoTitleController.text = addProductController.titleControllerList[0].text;
      _product = Product();
      _addProduct = AddProductModel();
      Provider.of<AddProductController>(Get.context!,listen: false).resetMetaSeoInfo();
    }
    _controller = TextfieldTagsController();


    if((Provider.of<AiController>(context, listen: false).generalSetupModel?.data?.searchTags ?? []).isNotEmpty) {
      for(int i = 0; i< (Provider.of<AiController>(context, listen: false).generalSetupModel?.data?.searchTags ?? []).length; i++) {
        if(!tagList.contains(Provider.of<AiController>(context, listen: false).generalSetupModel?.data?.searchTags ?? '')) {
          tagList.add(Provider.of<AiController>(context, listen: false).generalSetupModel?.data?.searchTags?[i] ?? '');
        }
      }
    }

    _loadData();
  }


  Future<void> _loadData() async {
    if(Provider.of<AiController>(Get.context!,listen: false).requestTypeImage) {
      await Provider.of<AiController>(Get.context!,listen: false).generateMetaSeoSetup(
          title: widget.title ?? '',
          description: widget.description ?? '',
          seoTitleController: _seoTitleController,
          seoDescriptionController: _seoDescriptionController,
          formInit: true
      );
    }
    Provider.of<AiController>(Get.context!,listen: false).setRequestType(false, willUpdate: false);
  }


  Future<void> route(bool isRoute, String name, String type, String? colorCode) async {

    if (isRoute) {
      if(type == 'meta'){metaImage = name;}
      else if(type == 'thumbnail'){thumbnailImage = name;}
      if(_update){

        if(Provider.of<AddProductImageController>(Get.context!,listen: false).imagesWithColor.isNotEmpty) {
          for(int index=0; index<Provider.of<AddProductImageController>(Get.context!,listen: false).imagesWithColor.length; index++) {
            String retColor = Provider.of<AddProductImageController>(Get.context!,listen: false).imagesWithColor[index].color!;
            String? bb;
            if(retColor.contains('#')){
              bb = retColor.replaceAll('#', '');
            }
            if(bb == colorCode) {
              Provider.of<AddProductImageController>(Get.context!,listen: false).setStringImage(index, name, colorCode!);
              break;
            }
          }
        }


      }else {

        if(Provider.of<AddProductImageController>(Get.context!,listen: false).imagesWithColor.isNotEmpty) {
          for(int index=0; index<Provider.of<AddProductImageController>(Get.context!,listen: false).imagesWithColor.length; index++) {
            String retColor = Provider.of<AddProductImageController>(Get.context!,listen: false).imagesWithColor[index].color!;
            String? bb;
            if(retColor.contains('#')){
              bb = retColor.replaceAll('#', '');
            }
            if(bb == colorCode) {
              Provider.of<AddProductImageController>(Get.context!,listen: false).setStringImage(index, name, colorCode!);
              break;
            }
          }
        }
        if(Provider.of<AddProductImageController>(Get.context!,listen: false).withoutColor.isNotEmpty) {
          for(int index=0; index<Provider.of<AddProductImageController>(Get.context!,listen: false).withoutColor.length; index++) {
          }
        }

        counter++;

        if(metaImage == ''){
          total = Provider.of<AddProductImageController>(Get.context!,listen: false).imagesWithColor.length+ Provider.of<AddProductImageController>(Get.context!,listen: false).withoutColor.length + 1;
        }else{
          total = Provider.of<AddProductImageController>(Get.context!,listen: false).imagesWithColor.length+ Provider.of<AddProductImageController>(Get.context!,listen: false).withoutColor.length + 2;
        }

        if(counter == total) {
          counter++;
          Provider.of<AddProductController>(Get.context!,listen: false).addProduct(context, _product!, _addProduct!, thumbnailImage, metaImage, !_update, tagList);
        }
      }
    }
  }


  // @override
  // void didUpdateWidget(AddProductSeoScreen oldWidget) {
  //   super.didUpdateWidget(oldWidget);
  //
  //   // Check if the product/unitPrice changed
  //   if (widget.unitPrice != oldWidget.unitPrice) {
  //     // Force update your local controllers or variables here
  //     print("SEO Screen Updated with Price: ${widget.unitPrice}");
  //
  //     // Example: if you have a controller
  //     // _unitPriceController.text = widget.unitPrice ?? '';
  //
  //     // If you are just using variables, call setState to refresh the UI
  //     setState(() {});
  //   }
  // }



  Future<void> _submit(AddProductController resProvider, VariationController variationController, AddProductImageController addProductImageController) async {
    final digitalProductController = Provider.of<DigitalProductController>(Get.context!,listen: false);
    final categoryController = Provider.of<CategoryController>(Get.context!,listen: false);

    resProvider.initUpload();
    counter = 0;
    addProductImageController.forgetTheUploadsOfTheLastTry();
    String seoDescription = _seoDescriptionController.text.trim();
    String seoTitle = _seoTitleController.text.trim();
    String? unit = widget.unit;
    String? brandId = widget.brandyId;
    String metaTitle =_seoTitleController.text.trim();
    String metaDescription =_seoDescriptionController.text.trim();
    String videoUrl = _youtubeLinkController.text.trim();
    String multiPlyWithQuantity = resProvider.isMultiply?'1':'0';
    int multi = int.parse(multiPlyWithQuantity);
    String productCode = resProvider.productCode.text;
    bool isColorImageEmpty = false;



    List<String> titleList = [];
    List<String> descriptionList = [];
    for(TextEditingController textEditingController in resProvider.titleControllerList) {
      titleList.add(textEditingController.text.trim());
    }
    for (var description in resProvider.descriptionControllerList) {
      descriptionList.add(description.text.trim());}


    if(addProductImageController.imagesWithColor.isNotEmpty) {
      for (int i=0; i<addProductImageController.imagesWithColor.length; i++) {
        if (!_update && addProductImageController.imagesWithColor[i].image == null && !isColorImageEmpty) {
          isColorImageEmpty = true;
        } else if (_update && addProductImageController.imagesWithColor[i].colorImage?.imageName == null && !isColorImageEmpty){
          isColorImageEmpty = true;
        }
      }
    }


    CategoryController categoryControllerr =  Provider.of<CategoryController>(context, listen: false);
    final taxController = Provider.of<AddProductTaxController>(context, listen: false);
    final imageController = Provider.of<AddProductImageController>(context, listen: false);
    final configModel = Provider.of<SplashController>(context, listen: false).configModel;

    bool? isValidateProduct;
    bool? isValidVariation;


    isValidateProduct = resProvider.validateGeneralInfo(
      context,
      categoryController: categoryControllerr,
      imageController: addProductImageController,
      existingProduct: widget.product,
      youtubeLink: resProvider.youtubeLinkController.text.trim(),
    );

    if(isValidateProduct) {
      isValidVariation = resProvider.validateVariations(
        context,
        digitalProductController: digitalProductController,
        variationController: variationController,
        taxController: taxController,
        imageController: imageController,
        configModel: configModel,

        unitPrice: resProvider.unitPriceController.text.trim(),
        currentStock: variationController.totalQuantityController.text.trim(),
        orderQuantity: resProvider.minimumOrderQuantityController.text.trim(),
        shippingCost: resProvider.shippingCostController.text.trim(),
        isUpdate: widget.product != null,
      );
    }


    if(!isValidateProduct) {
      widget.onTabChanged(0);
      return;
    } else if (!(isValidVariation ?? false)) {
      widget.onTabChanged(1);
      return;
    } else if(!_update && !variationController.attributeList![0].active && imageController.withoutColor.isEmpty) {
      showCustomSnackBarWidget(getTranslated('upload_product_image', context), context, sanckBarType: SnackBarType.warning);
      widget.onTabChanged(0);
      return;
    } else if(_update && !variationController.attributeList![0].active && (widget.product?.imagesFullUrl ?? []).isEmpty && imageController.withoutColor.isEmpty) {
      showCustomSnackBarWidget(getTranslated('upload_product_image', context), context, sanckBarType: SnackBarType.warning);
      widget.onTabChanged(0);
      return;
    } else {
      if(Provider.of<ShopController>(context, listen: false).shopModel?.setupGuideApp != null && Provider.of<ShopController>(context, listen: false).shopModel?.setupGuideApp?['add_new_product'] != 1) {
        Provider.of<ShopController>(context, listen: false).updateTutorialFlow('add_new_product');
        Provider.of<ShopController>(context, listen: false).updateSetupGuideApp('add_new_product', 1);
      }
      _addProduct = AddProductModel();
      _addProduct!.titleList = titleList;
      _addProduct!.descriptionList = descriptionList;
      _addProduct!.videoUrl = videoUrl;
      _product!.taxIds = widget.tax;
      _product!.taxModel = resProvider.taxTypeIndex == 0 ? 'include' : 'exclude';
      _product!.unitPrice = PriceConverter.systemCurrencyToDefaultCurrency(double.parse(widget.unitPrice!), context);
      _product!.discount = resProvider.discountTypeIndex == 0 ?
      double.parse(widget.discount!) : PriceConverter.systemCurrencyToDefaultCurrency(double.parse(widget.discount!), context);
      _product!.productType = resProvider.productTypeIndex == 0 ? 'physical' : 'digital';
      _product!.unit = unit;
      _product!.code = productCode;
      _product!.shippingCost = PriceConverter.systemCurrencyToDefaultCurrency(double.parse(widget.shippingCost!), context);
      _product!.multiplyWithQuantity = multi;
      _product!.brandId = Provider.of<SplashController>(Get.context!, listen: false).configModel!.brandSetting == "1" && resProvider.productTypeIndex != 1 ? int.parse(brandId!) : null;
      _product!.metaTitle = metaTitle;
      _product!.metaDescription = metaDescription;
      _product!.currentStock = int.parse(widget.currentStock!);
      _product!.minimumOrderQty = int.parse(widget.minimumOrderQuantity!);
      _product!.metaTitle = seoTitle;
      _product!.metaDescription = seoDescription;
      _product!.discountType = resProvider.discountType;
      _product!.digitalProductType = Provider.of<DigitalProductController>(Get.context!,listen: false).digitalProductTypeIndex == 0 ? 'ready_after_sell' : 'ready_product';
      _product!.digitalFileReady = digitalProductController.digitalProductFileName;
      _product!.categoryIds = [];
      _product!.categoryIds!.add(CategoryIds(id: widget.categoryId));

      if (categoryController.subCategoryIndex != 0) {
        _product!.categoryIds!.add(CategoryIds(
            id: widget.subCategoryId));}

      if (categoryController.subSubCategoryIndex != 0) {
        _product!.categoryIds!.add(CategoryIds(
            id: widget.subSubCategoryId));}

      _addProduct!.colorCodeList =[];
      _addProduct!.colorCodeList!.addAll(variationController.colorCodeList);

      _addProduct!.languageList = [];
      if(Provider.of<SplashController>(context, listen:false).configModel!.languageList!=null &&
          Provider.of<SplashController>(context, listen:false).configModel!.languageList!.isNotEmpty){
        for(int i=0; i<Provider.of<SplashController>(context, listen:false).
        configModel!.languageList!.length;i++){
          _addProduct!.languageList!.insert(i, Provider.of<SplashController>(context, listen:false).configModel!.languageList![i].code) ;
        }
      }


      if(widget.product != null){
        for (ImageModel value in addProductImageController.imagesWithColor) {
          ///if on online -> value.colorImage?.imageName?.path
          ///if on offline -> value.image?.path
          if(value.image?.path == null && value.colorImage?.imageName?.path == null) {
            showCustomSnackBarWidget('${getTranslated('please_add_color_image', context)}', context);
            return;
          }
        }


        if(addProductImageController.selectedLogoFile != null){
          await addProductImageController.addProductImage(context,addProductImageController.thumbnailImageModel, route, update: _update);

        }

        if(addProductImageController.selectedMetaImageFile != null){
          await addProductImageController.addProductImage(Get.context!, addProductImageController.metaImageModel, route, update: _update);

        }

        if (mounted) {
          await addProductImageController.onUploadColorImages(
            context: context,
            isUpdate: _update,
            productId: _product?.id,
            callBack: route,
          );

        }

        if(addProductImageController.withoutColor.isNotEmpty) {
          for(int i =0; i<addProductImageController.withoutColor.length; i++) {
            if(addProductImageController.withoutColor[i].image != null){
              await addProductImageController.addProductImage(Get.context!, addProductImageController.withoutColor[i], route, index: i, update: _update);
            }
          }
        }
      }

      else{
        if(addProductImageController.selectedLogoFile != null){
          await addProductImageController.addProductImage(context, addProductImageController.thumbnailImageModel, route);
        }

        if(addProductImageController.selectedMetaImageFile != null) {
          await addProductImageController.addProductImage(Get.context!, addProductImageController.metaImageModel,route);
        }


        if(addProductImageController.imagesWithColor.isNotEmpty) {
          for(int i =0; i<addProductImageController.imagesWithColor.length; i++) {
            await addProductImageController.addProductImage(Get.context!, addProductImageController.imagesWithColor[i], route);
          }
        }


        if(addProductImageController.withoutColor.isNotEmpty){
          for(int i =0; i<addProductImageController.withoutColor.length; i++) {
            await addProductImageController.addProductImage(Get.context!, addProductImageController.withoutColor[i], route);
          }
        }

      }
    }



    if(widget.product != null) {
      Provider.of<AddProductController>(Get.context!,listen: false).addProduct(Get.context!, _product!, _addProduct!, thumbnailImage, metaImage, widget.product == null, tagList);
    }
  }

  void _writeForSearch(AiController aiController) {
    if (widget.title == null) {
      showCustomSnackBarWidget('${getTranslated('product_name_required', context)}', context);
    } else if (widget.description == null) {
      showCustomSnackBarWidget('${getTranslated('product_description_required', context)}', context);
    } else {
      aiController.generateMetaSeoSetup(
        title: widget.title ?? '',
        description: widget.description ?? '',
        seoTitleController: _seoTitleController,
        seoDescriptionController: _seoDescriptionController,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return PopScope(
      canPop: Navigator.canPop(context),
      onPopInvokedWithResult: (didPop, result) async {
        Provider.of<AddProductController>(context, listen: false).setSelectedPageIndex(1, isUpdate: true);
      },
      child: Scaffold(
        body: Consumer4<VariationController, AddProductController, AiController, AddProductImageController>(
          builder: (context, variationController, resProvider, aiController, images, _) {
            final bool isReady = (variationController.attributeList?.isNotEmpty ?? false) &&
                categoryController.categoryList != null &&
                Provider.of<SplashController>(context, listen: false).colorList != null;

            return Column(children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(top: 4, bottom: 4),
                  child: !isReady
                      ? const LavkooBonesWidget(height: 210, count: 3, padding: EdgeInsets.symmetric(horizontal: 16))
                      : Column(children: [
                          _tags(context),
                          _listing(context, aiController, images),
                          _settings(context, aiController),
                        ]),
                ),
              ),
              AddProductFootWidget(
                actionText: _update ? getTranslated('update', context)! : getTranslated('submit', context)!,
                isBusy: resProvider.isLoading || images.isLoading,
                isAiAtWork: aiController.addProductMetaScreenLoading,
                onBack: () {
                  widget.onTabChanged(1);
                  resProvider.setSelectedPageIndex(1, isUpdate: true);
                },
                onAction: () => _submit(resProvider, variationController, images),
              ),
            ]);
          },
        ),
      ),
    );
  }

  Widget _tags(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return AddProductSectionWidget(
      index: 1,
      title: getTranslated('tags', context)!,
      subTitle: getTranslated('tags_note', context),
      childrens: [
        TextFieldTags(
          textfieldTagsController: _controller,
          initialTags: (tagList.isNotEmpty) ? tagList : const [],
          textSeparators: const [' ', ','],
          letterCase: LetterCase.normal,
          validator: (String? tag) {
            if (tag == 'php') {
              return getTranslated('tag_not_allowed', context);
            } else if (_controller!.getTags!.contains(tag)) {
              return getTranslated('tag_already_there', context);
            }
            return null;
          },
          inputfieldBuilder: (context, tec, fn, error, onChanged, onSubmitted) {
            return (context, sc, tags, onTagDelete) {
              tagList = tags;

              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                TextField(
                  controller: tec,
                  focusNode: fn,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.all(14),
                    labelText: getTranslated('tag_add', context),
                    errorText: error,
                    suffixIcon: IconButton(
                      tooltip: getTranslated('add', context),
                      onPressed: () => onSubmitted?.call(tec.text),
                      icon: Icon(Icons.add_circle_rounded, color: palette.primary),
                    ),
                  ),
                  onChanged: onChanged,
                  onSubmitted: onSubmitted,
                ),
                if (tags.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  ProductChosenWidget(names: tags, onRemoved: (int index) => onTagDelete(tags[index])),
                ],
              ]);
            };
          },
        ),
      ],
    );
  }

  Widget _listing(BuildContext context, AiController aiController, AddProductImageController images) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String kept = widget.product == null
        ? ''
        : (_product!.metaSeoInfo != null ? _product!.metaSeoInfo?.imageFullUrl?.path : _product!.metaImageFullUrl?.path) ?? '';

    return AddProductSectionWidget(
      index: 2,
      isAiGenerating: aiController.metaSeoLoading,
      title: getTranslated('product_seo', context)!,
      subTitle: getTranslated('add_meta_titles_descriptions_and_images_for_products', context)!,
      aiWidget: AiFillButtonWidget(
        isBusy: aiController.metaSeoLoading,
        about: getTranslated('product_seo', context),
        onTap: () => _writeForSearch(aiController),
      ),
      childrens: [
        CustomTextFieldWidget(
          formProduct: true,
          border: true,
          textInputType: TextInputType.name,
          focusNode: _seoTitleNode,
          controller: _seoTitleController,
          nextNode: _seoDescriptionNode,
          textInputAction: TextInputAction.next,
          hintText: getTranslated('meta_title', context),
        ),
        const SizedBox(height: 14),
        CustomTextFieldWidget(
          formProduct: true,
          isDescription: true,
          border: true,
          controller: _seoDescriptionController,
          focusNode: _seoDescriptionNode,
          textInputAction: TextInputAction.next,
          textInputType: TextInputType.multiline,
          maxLine: 3,
          hintText: getTranslated('meta_description_hint', context),
        ),
        const SizedBox(height: 16),
        Row(children: [
          SizedBox(
            width: 104,
            child: ProductPhotoTileWidget(
              label: getTranslated('click_to_add', context)!,
              picture: images.selectedMetaImageFile != null
                  ? Image.file(File(images.selectedMetaImageFile!.path), fit: BoxFit.cover)
                  : kept.isNotEmpty
                      ? CustomImageWidget(image: kept, fit: BoxFit.cover)
                      : null,
              onPick: () => images.pickImage(false, true, false, null),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(getTranslated('meta_image', context)!, style: robotoMedium.copyWith(fontSize: 14, color: palette.text)),
              const SizedBox(height: 4),
              MediaGuidanceWidget(
                of: 'social_sharing',
                otherwise: '${getTranslated('jpg_png_less_then_1_mb', context) ?? ''} ${getTranslated('ratio_1_1', context) ?? ''}',
                style: robotoRegular.copyWith(fontSize: 12.5, height: 1.5, color: palette.mutedText),
              ),
            ]),
          ),
        ]),
      ],
    );
  }

  Widget _settings(BuildContext context, AiController aiController) {
    return AddProductSectionWidget(
      index: 3,
      isAiGenerating: aiController.metaSeoLoading,
      title: getTranslated('product_seo_settings', context)!,
      subTitle: getTranslated('setup_how_to_indexing_snippet_preview', context)!,
      aiWidget: AiFillButtonWidget(
        isBusy: aiController.metaSeoLoading,
        about: getTranslated('product_seo_settings', context),
        onTap: () => _writeForSearch(aiController),
      ),
      childrens: const [MetaSeoWidget()],
    );
  }

  @override
  bool get wantKeepAlive => true;
}
