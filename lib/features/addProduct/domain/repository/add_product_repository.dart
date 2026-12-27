import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/exception/api_error_handler.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/add_product_model.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/image_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/repository/add_product_repository_interface.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/features/storefront/seller_market_choice.dart';
import 'package:syriacosmeticsmanger/features/storefront/storefront_config.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/upload.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';

class AddProductRepository implements AddProductRepositoryInterface {
  final DioClient? dioClient;
  final SharedPreferences? sharedPreferences;
  final bool storefrontsEnabled;
  AddProductRepository({
    required this.dioClient,
    this.sharedPreferences,
    this.storefrontsEnabled = StorefrontConfig.enabled,
  });

  /// The attributes a product form may offer, for the market the product is being authored IN (B-12).
  ///
  /// **`storefront_country` is not the same question as the storefront of the request, and that is the whole point of
  /// sending it.** `GET /api/v1/attributes` carries no storefront middleware, so a request of this app falls through and
  /// is narrowed by the market its `X-Storefront` header names — which answers "what does my storefront SHOW". A product
  /// FORM has to ask "what does this country OFFER", because an attribute an operator defined for a market is the set a
  /// product of that market may be authored with, and the two answers are not the same set. The backend already takes the
  /// second question: `AttributeController::get_attributes()` reads an optional `storefront_country` and answers through
  /// `AttributeRepository::getListOfferedIn()`, which drops the request's own scope and asks for the NAMED country.
  ///
  /// Nothing is sent while storefronts are off, so the answer is the one this screen has always had.
  @override
  Future<ApiResponse> getAttributeList(String languageCode) async {
    try {
      final String? market = _marketCountryCode();
      final response = await dioClient!.get(
        market == null
            ? AppConstants.attributeUri
            : '${AppConstants.attributeUri}?storefront_country=$market',
        options: Options(headers: {AppConstants.langKey: languageCode}),
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  /// The market the seller works in, or null while storefronts are off: the form then names no country at all.
  String? _marketCountryCode() {
    final SharedPreferences? preferences = sharedPreferences;
    if (preferences == null) {
      return null;
    }

    return SellerMarketChoice(preferences, enabled: storefrontsEnabled)
        .current()
        .countryCode;
  }

  @override
  Future<ApiResponse> getEditProduct(int? id) async {
    try {
      final response =
          await dioClient!.get('${AppConstants.editProductUri}/$id');
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> getCategoryList(String languageCode) async {
    try {
      final response = await dioClient!.get(
        AppConstants.categoryUri,
        options: Options(headers: {AppConstants.langKey: languageCode}),
      );
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> getSubCategoryList() async {
    try {
      final response = await dioClient!.get(AppConstants.categoryUri);
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> getSubSubCategoryList() async {
    try {
      final response = await dioClient!.get(AppConstants.categoryUri);
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> addImage(BuildContext context, ImageModel imageForUpload,
      bool colorActivate) async {
    http.MultipartRequest request = http.MultipartRequest(
        'POST',
        Uri.parse(
          '${dioClient!.baseUrl}${AppConstants.uploadProductImageUri}',
        ));
    if (kDebugMode) {
      print('==image is exist or not=${imageForUpload.image?.path}');
    }
    request.headers.addAll(dioClient!.multipartHeaders(
        token: Provider.of<AuthController>(context, listen: false)
            .getUserToken()));
    if (imageForUpload.image != null) {
      File file = File(imageForUpload.image!.path);
      request.files.add(http.MultipartFile(
          'image', file.readAsBytes().asStream(), file.lengthSync(),
          filename: file.path.split('/').last));
    }
    Map<String, String> fields = {};
    fields.addAll(<String, String>{
      'type': imageForUpload.type!,
      'color': imageForUpload.color!,
      'colors_active': colorActivate.toString()
    });
    request.fields.addAll(fields);
    if (kDebugMode) {
      print('=====> ${request.url.path}\n${request.fields}');
    }

    http.StreamedResponse response = await Upload.send(request);
    if (response.statusCode == Upload.unreachable) return ApiChecker.refusalOf(response.statusCode, '');
    var res = await http.Response.fromStream(response);
    if (kDebugMode) {
      print('=====Response body is here==>${res.body}');
    }

    try {
      // A rejected upload used to be wrapped as a success carrying a 401, so
      // ApiChecker saw no error to classify and showed a generic "something
      // went wrong" instead of ending the session. The seller could retry
      // forever with a credential that would never be accepted.
      if (response.statusCode == 401) {
        return ApiResponse.withError('unauthorized');
      }

      return ApiResponse.withSuccess(Response(
          statusCode: response.statusCode,
          requestOptions: RequestOptions(path: ''),
          statusMessage: response.reasonPhrase,
          data: res.body));
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  void _setRequestHeaders(String? token) {
    dioClient!.updateAuthToken(
      token ??
          Provider.of<AuthController>(Get.context!, listen: false)
              .getUserToken(),
    );
  }

  Future<Map<String, dynamic>> _prepareRequestData({
    required Product product,
    required AddProductModel addProduct,
    required Map<String, dynamic> attributes,
    List<Map<String, dynamic>>? productImages,
    String? thumbnail,
    String? metaImage,
    required bool isAdd,
    required bool isActiveColor,
    required List<ColorImage> colorImageObject,
    required List<String?> tags,
    String? digitalFileReady,
    DigitalVariationModel? digitalVariationModel,
    bool? isDigitalVariationActive,
  }) async {
    final fields = <String, dynamic>{};

    // Add basic product fields
    _addBasicProductFields(
        fields,
        product,
        addProduct,
        productImages,
        thumbnail,
        metaImage,
        isActiveColor,
        tags,
        digitalFileReady,
        digitalVariationModel);

    // Add color images if needed
    if (!(product.productType == 'digital' ||
        (addProduct.colorCodeList != null &&
            addProduct.colorCodeList!.isEmpty))) {
      fields['color_image'] = jsonEncode(_prepareColorImages(colorImageObject));
    } else {
      fields['color_image'] = jsonEncode([]);
    }

    // Add meta SEO info if available
    if (product.metaSeoInfo != null) {
      _addMetaSeoFields(fields, product.metaSeoInfo!);
    }

    // Add category hierarchy
    _addCategoryFields(fields, product.categoryIds!);

    // Handle update case
    if (!isAdd) {
      fields.addAll({'_method': 'put', 'id': product.id});
    }

    // Add attributes if present
    if (attributes.isNotEmpty) {
      fields.addAll(attributes);
    }

    // Add digital variation data if active
    if (isDigitalVariationActive == true) {
      _addDigitalVariationFields(fields, digitalVariationModel!);
    }

    return fields;
  }

  List<Map<String, dynamic>> _prepareColorImages(
      List<ColorImage> colorImageObject) {
    return colorImageObject
        .where((image) =>
            image.imageName?.key != 'null' && image.imageName?.key != null)
        .map((image) => {
              'color': image.color,
              'image_name': image.imageName?.key,
              'storage': image.storage ?? 'public',
            })
        .toList();
  }

  void _addBasicProductFields(
      Map<String, dynamic> fields,
      Product product,
      AddProductModel addProduct,
      List<Map<String, dynamic>>? productImages,
      String? thumbnail,
      String? metaImage,
      bool isActiveColor,
      List<String?> tags,
      String? digitalFileReady,
      DigitalVariationModel? digitalVariationModel) {
    fields.addAll({
      'name': jsonEncode(addProduct.titleList),
      'description': jsonEncode(addProduct.descriptionList),
      'unit_price': product.unitPrice,
      'discount': product.discount,
      'discount_type': product.discountType,
      'tax_ids': jsonEncode(product.taxIds),
      'tax_model': product.taxModel,
      'category_id': product.categoryIds![0].id,
      'unit': product.unit,
      'brand_id': Provider.of<SplashController>(Get.context!, listen: false)
                  .configModel!
                  .brandSetting ==
              "1"
          ? product.brandId
          : null,
      'meta_title': product.metaTitle,
      'meta_description': product.metaDescription,
      'lang': jsonEncode(addProduct.languageList),
      'colors': jsonEncode(addProduct.colorCodeList),
      'images': jsonEncode(productImages),
      'thumbnail': thumbnail,
      'colors_active': isActiveColor,
      'video_url': addProduct.videoUrl,
      'meta_image': metaImage,
      'current_stock': product.currentStock,
      'shipping_cost': product.shippingCost,
      'multiply_qty': product.multiplyWithQuantity,
      'code': product.code,
      'minimum_order_qty': product.minimumOrderQty,
      'product_type': product.productType,
      'digital_product_type': product.digitalProductType,
      'digital_file_ready': digitalFileReady ?? product.digitalFileReady,
      'tags': jsonEncode(tags),
      'publishing_house':
          jsonEncode(digitalVariationModel?.publishingHouse ?? []),
      'authors': jsonEncode(digitalVariationModel?.authors ?? []),
      ..._currencyOfTheAmounts(product),
    });
  }

  /// The currency the amounts of the form are in, which the server stores them by. The key is left out for a product the
  /// platform's own settings price, as it always was.
  Map<String, dynamic> _currencyOfTheAmounts(Product product) {
    final MarketMoney? money = MarketMoney.of(product.money);

    return money == null
        ? <String, dynamic>{}
        : <String, dynamic>{'currency': money.currencyCode};
  }

  void _addMetaSeoFields(Map<String, dynamic> fields, MetaSeoInfo metaSeoInfo) {
    fields.addAll({
      "meta_index": metaSeoInfo.metaIndex,
      "meta_no_follow": metaSeoInfo.metaNoFollow,
      "meta_no_image_index": metaSeoInfo.metaNoImageIndex,
      "meta_no_archive": metaSeoInfo.metaNoArchive,
      "meta_no_snippet": metaSeoInfo.metaNoSnippet,
      "meta_max_snippet": metaSeoInfo.metaMaxSnippet,
      "meta_max_snippet_value": metaSeoInfo.metaMaxSnippetValue,
      "meta_max_video_preview": metaSeoInfo.metaMaxVideoPreview,
      "meta_max_video_preview_value": metaSeoInfo.metaMaxVideoPreviewValue,
      "meta_max_image_preview": metaSeoInfo.metaMaxImagePreview,
      "meta_max_image_preview_value": metaSeoInfo.metaMaxImagePreviewValue,
    });
  }

  void _addCategoryFields(
      Map<String, dynamic> fields, List<CategoryIds> categoryIds) {
    if (categoryIds.length > 1) {
      fields['sub_category_id'] = categoryIds[1].id;
    }
    if (categoryIds.length > 2) {
      fields['sub_sub_category_id'] = categoryIds[2].id;
    }
  }

  void _addDigitalVariationFields(Map<String, dynamic> fields,
      DigitalVariationModel digitalVariationModel) {
    fields.addAll({
      'extensions_type': jsonEncode(digitalVariationModel.variationType),
      'digital_product_variant_key':
          jsonEncode(digitalVariationModel.digitalVariantKeyMap),
      'digital_product_sku':
          jsonEncode(digitalVariationModel.digitalVariantSku),
      'digital_product_price':
          jsonEncode(digitalVariationModel.digitalVariantPrice),
    });

    if (digitalVariationModel.variationType != null) {
      for (int i = 0; i < digitalVariationModel.variationType!.length; i++) {
        fields['extensions_options_${digitalVariationModel.variationType![i]}'] =
            jsonEncode(digitalVariationModel.variationKeys![i]);
      }
    }
  }

  @override
  Future<ApiResponse> addProduct(
      Product product,
      AddProductModel addProduct,
      Map<String, dynamic> attributes,
      List<Map<String, dynamic>>? productImages,
      String? thumbnail,
      String? metaImage,
      bool isAdd,
      bool isActiveColor,
      List<ColorImage> colorImageObject,
      List<String?> tags,
      String? digitalFileReady,
      DigitalVariationModel? digitalVariationModel,
      bool? isDigitalVariationActive,
      String? token) async {
    _setRequestHeaders(token);

    final requestData = await _prepareRequestData(
      product: product,
      addProduct: addProduct,
      attributes: product.productType == 'digital' ? {} : attributes,
      productImages: productImages,
      thumbnail: thumbnail,
      metaImage: metaImage,
      isAdd: isAdd,
      isActiveColor: isActiveColor,
      colorImageObject: colorImageObject,
      tags: tags,
      digitalFileReady: digitalFileReady,
      digitalVariationModel: digitalVariationModel,
      isDigitalVariationActive: isDigitalVariationActive,
    );

    debugPrint("===1234===>>$requestData");
    debugPrint("===1234===>>${product.unitPrice}");

    if (product.productType == 'digital') {
      try {
        List<MultipartWithKey> multiPartFiles =
            await processItems(digitalVariationModel);

        Response response = await dioClient!.postMultipart(
          isAdd
              ? AppConstants.addProductUri
              : '${AppConstants.updateProductUri}/${product.id}',
          data: requestData,
          files: multiPartFiles,
        );

        return ApiResponse.withSuccess(response);
      } catch (e) {
        return ApiResponse.withError(ApiErrorHandler.getMessage(e));
      }
    } else {
      try {
        Response response = await dioClient!.post(
          isAdd
              ? AppConstants.addProductUri
              : '${AppConstants.updateProductUri}/${product.id}',
          data: requestData,
        );

        return ApiResponse.withSuccess(response);
      } catch (e) {
        return ApiResponse.withError(ApiErrorHandler.getMessage(e));
      }
    }
  }

  Future<List<MultipartWithKey>> processItems(
      DigitalVariationModel? digitalVariationModel) async {
    List<MultipartWithKey> multipartBody = [];

    if (digitalVariationModel?.digitalVariantFiles != null) {
      await Future.forEach(digitalVariationModel!.digitalVariantFiles!.keys,
          (key) async {
        if (digitalVariationModel.digitalVariantFiles![key] != null) {
          MultipartFile multiPartFile = MultipartFile.fromBytes(
            await digitalVariationModel.digitalVariantFiles![key].readAsBytes(),
            filename:
                basename(digitalVariationModel.digitalVariantFiles![key].name),
          );
          multipartBody.add(MultipartWithKey(
              key: 'digital_files_$key', multipartFile: multiPartFile));
        }
      });
    }

    if (digitalVariationModel?.digitalProductPreview != null) {
      MultipartFile multiPartFile = MultipartFile.fromBytes(
        await digitalVariationModel!.digitalProductPreview!.readAsBytes(),
        filename: basename(digitalVariationModel.digitalProductPreview!.name),
      );
      multipartBody.add(
          MultipartWithKey(key: 'preview_file', multipartFile: multiPartFile));
    }

    return multipartBody;
  }

  @override
  Future<ApiResponse> uploadDigitalProduct(File? filePath, String token) async {
    http.MultipartRequest request = http.MultipartRequest(
        'POST',
        Uri.parse(
            '${dioClient!.baseUrl}${AppConstants.digitalProductUpload}'));
    request.headers.addAll(dioClient!.multipartHeaders(token: token));
    if (filePath != null) {
      Uint8List list = await filePath.readAsBytes();
      var part = http.MultipartFile(
          'digital_file_ready', filePath.readAsBytes().asStream(), list.length,
          filename: basename(filePath.path));
      request.files.add(part);
    }

    Map<String, String> fields = {};
    fields.addAll(<String, String>{});

    request.fields.addAll(fields);
    if (kDebugMode) {
      print('=====> ${request.url.path}\n${request.fields}');
    }

    http.StreamedResponse response = await Upload.send(request);
    if (response.statusCode == Upload.unreachable) return ApiChecker.refusalOf(response.statusCode, '');
    var res = await http.Response.fromStream(response);
    if (kDebugMode) {
      print('=====Response body is here==>${res.body}');
    }

    try {
      return ApiResponse.withSuccess(Response(
          statusCode: response.statusCode,
          requestOptions: RequestOptions(path: ''),
          statusMessage: response.reasonPhrase,
          data: res.body));
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> updateProductQuantity(
      int? productId, int currentStock, List<Variation> variation) async {
    try {
      final response =
          await dioClient!.post(AppConstants.updateProductQuantity, data: {
        "product_id": productId,
        "current_stock": currentStock,
        "variation": variation,
        "_method": "put"
      });
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> updateRestockProductQuantity(
      int? productId, int currentStock, List<Variation> variation) async {
    try {
      final response = await dioClient!
          .post(AppConstants.restockUpdateProductQuantity, data: {
        "product_id": productId,
        "current_stock": currentStock,
        "variation": jsonEncode(variation),
        // "_method":"put"
      });
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> deleteProductImage(
      String id, String name, String? color) async {
    try {
      final response = await dioClient!.get(
          "${AppConstants.deleteProductImage}?id=$id&name=$name&color=$color");
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> deleteProductPreview(int? id) async {
    try {
      final response = await dioClient!
          .get("${AppConstants.deleteProductPreview}?product_id=$id");
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> getProductImage(String id) async {
    try {
      final response =
          await dioClient!.get("${AppConstants.getProductImage}$id");
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> deleteDigitalVariationFile(
      int? productId, String variantKey) async {
    try {
      final response = await dioClient!.post(
          AppConstants.deleteDigitalProductVariationFile,
          data: {"product_id": productId, "variant_key": variantKey});
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> getDigitalAuthor() async {
    try {
      final response = await dioClient!.get(AppConstants.digitalAuthorList);
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> getPublishingHouse() async {
    try {
      final response =
          await dioClient!.get(AppConstants.digitalPublishingHouse);
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future<ApiResponse> getTaxVatList() async {
    try {
      final response = await dioClient!.get(AppConstants.getTaxVatList);
      return ApiResponse.withSuccess(response);
    } catch (e) {
      return ApiResponse.withError(ApiErrorHandler.getMessage(e));
    }
  }

  @override
  Future add(value) {
    // TODO: implement add
    throw UnimplementedError();
  }

  @override
  Future delete(int id) {
    // TODO: implement delete
    throw UnimplementedError();
  }

  @override
  Future get(String id) {
    // TODO: implement get
    throw UnimplementedError();
  }

  @override
  Future getList({int? offset = 1}) {
    // TODO: implement getList
    throw UnimplementedError();
  }

  @override
  Future update(Map<String, dynamic> body, int id) {
    // TODO: implement update
    throw UnimplementedError();
  }
}
