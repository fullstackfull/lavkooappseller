import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:syriacosmeticsmanger/helper/tells_what_was_not_read.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/restock/domain/models/restock_brand_model.dart';
import 'package:syriacosmeticsmanger/features/restock/domain/services/restock_service_interface.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import '../domain/models/restock_product_model.dart';


class RestockController with ChangeNotifier, TellsWhatWasNotRead {
  final RestockServiceInterface restockServiceInterface;
  RestockController({required this.restockServiceInterface});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _searchText;
  String? get searchText => _searchText;

  RestockProductModel? restockProductModel;

  List<Brands>? brands;

  int _categoryIndex = 0;
  int get categoryIndex => _categoryIndex;

  int? _categoryId;
  int? get categoryId => _categoryId;


  String? _startDate;
  String? get startDate => _startDate;

  String? _endDate;
  String? get endDate => _endDate;

  bool _isSearching = false;
  bool get isSearching => _isSearching;

  List<TextEditingController> variationQuantityController = [];
  List<FocusNode> variationQuantityFocusnode = [];

  final TextEditingController _totalQuantityController = TextEditingController(text: '1');
  TextEditingController get totalQuantityController => _totalQuantityController;


  Future<void> getRestockBrandList() async {
    brands = [];
    final ApiResponse apiResponse = await restockServiceInterface.getRestockBrandList();

    if (apiResponse.response?.statusCode == 200) {
      brands = RestockBrand.fromJson(apiResponse.response?.data).brands;
      notifyListeners();
    }
  }


  /// Forgets that buyers asked for a product; they are not told of it any more.
  Future<void> deleteRestockListItem(int id) async {
    final ApiResponse apiResponse = await restockServiceInterface.deleteRestockItem(id);

    if (apiResponse.response?.statusCode == 200) {
      restockProductModel?.data?.removeWhere((Data request) => request.id == id);
      restockProductModel?.totalSize = (restockProductModel?.totalSize ?? 1) - 1;
      notifyListeners();
    } else {
      ApiChecker.checkApi(apiResponse);
    }
  }


  bool get isNarrowed =>
      _categoryId != null || (_searchText ?? '').trim().isNotEmpty || filterCount > 0;

  /// How many things the list is narrowed by on its filter sheet.
  int get filterCount => (_startDate == null ? 0 : 1) + _chosenBrands.length;

  Iterable<Brands> get _chosenBrands => (brands ?? <Brands>[]).where((Brands brand) => brand.checked ?? false);

  int _lastAsked = 0;

  Future<void> getRestockProductList(int offset) async {
    readsAgain();
    if(offset == 1) {
      restockProductModel = null;
    }

    Map<dynamic, dynamic> data = {
      'brand_ids' : jsonEncode([for(final Brands brand in _chosenBrands) brand.id]),
      'category_id' : _categoryId,
      'search' : _searchText,
      'restock_start_date' : _startDate,
      'restock_end_date' : _endDate,
      'offset' : offset
    };


    _isLoading = true;
    final int asked = ++_lastAsked;
    ApiResponse apiResponse = await restockServiceInterface.getRestockProductList(data);
    // The answer to a question that another one has overtaken.
    if (asked != _lastAsked) return;

    if (apiResponse.response != null  && apiResponse.response!.statusCode == 200) {
      _isLoading = false;
      if(offset == 1) {
        restockProductModel = RestockProductModel.fromJson(apiResponse.response?.data);
      } else {
        restockProductModel!.data!.addAll(RestockProductModel.fromJson(apiResponse.response?.data).data!);
        restockProductModel!.offset = RestockProductModel.fromJson(apiResponse.response?.data).offset;
        restockProductModel!.totalSize = RestockProductModel.fromJson(apiResponse.response?.data).totalSize;
      }
      _isLoading = false;
      notifyListeners();
    } else {
      _isLoading = false;
      wasNotRead(apiResponse);
      notifyListeners();
    }
  }



  void setIndex(int index, int? id, {bool notify = true}) {
    _categoryIndex = index;
    _categoryId = id;
    if(notify){
      notifyListeners();
    }
  }


  /// The days the requests are to come from; none of them where nothing is given.
  void selectDate(String? startDate, String? endDate) {
    _startDate = startDate;
    _endDate = endDate;
  }


  void setSearching(bool value, {bool isUpdate = true}) {
    _isSearching = value;
    if(!value){
      _searchText = null;
    }
    if(isUpdate){
      notifyListeners();
    }
  }

  void setSearchText(String? value, {bool isUpdate = true}) {
    _searchText = value;
  }


  void checkedToggleBrand(int index){
    brands![index].checked = !(brands![index].checked ?? false);
    notifyListeners();
  }

  /// Takes away what was chosen on the filter sheet, and reads the list as it stands without it.
  Future<void> resetChecked() {
    selectDate(null, null);
    for(final Brands brand in _chosenBrands.toList()) {
      brand.checked = false;
    }
    return getRestockProductList(1);
  }

  void initVariationController(List<Variation> variations) {
    variationQuantityController = [];
    variationQuantityFocusnode = [];
    for(Variation v in variations) {
      variationQuantityController.add(TextEditingController(text: v.qty.toString()));
      variationQuantityFocusnode.add(FocusNode());
    }
  }


  Future<void> updateRestockProductQuantity(BuildContext context, int? productId, int currentStock, List<Variation> variations) async {
    if(kDebugMode){
      print("variation======>${variations.length}/${variations.toList()}");
    }
    List<Variation> updatedVariations = [];
    for(int i=0; i<variations.length; i++){
      updatedVariations.add(Variation(type: variations[i].type,
          sku: variations[i].sku,
          price: variations[i].price,
          qty: int.parse(variationQuantityController[i].text)
      ));
    }
    _isLoading = true;
    notifyListeners();


    ApiResponse apiResponse = await restockServiceInterface.updateRestockProductQuantity(productId, currentStock, updatedVariations);
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      _isLoading = false;
      Navigator.pop(Get.context!);
      showCustomSnackBarWidget(getTranslated('quantity_updated_successfully', Get.context!), Get.context!, isError: false);
      await getRestockProductList(1);
    } else {
      _isLoading = false;
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
  }



  Future<void> updateProductQuantity(BuildContext context, int? productId, int currentStock, List<Variation> variations) async {
    if(kDebugMode){
      print("variation======>${variations.length}/${variations.toList()}");
    }
    List<Variation> updatedVariations = [];
    for(int i=0; i<variations.length; i++){
      updatedVariations.add(Variation(type: variations[i].type,
          sku: variations[i].sku,
          price: variations[i].price,
          qty: int.parse(variationQuantityController[i].text)
      ));
    }
    _isLoading = true;
    notifyListeners();
    ApiResponse apiResponse = await restockServiceInterface.updateProductQuantity(productId, currentStock, updatedVariations);
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      _isLoading = false;
      Navigator.pop(Get.context!);
      showCustomSnackBarWidget(getTranslated('quantity_updated_successfully', Get.context!), Get.context!, isError: false);
      Provider.of<ProductController>(Get.context!, listen: false).getStockOutProductList(1, LocalizationController.apiLanguageCode(Get.context!));
    } else {
      _isLoading = false;
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
  }


  void calculateVariationQuantity(){
    int variationTotalQuantity = 0;
    if(variationQuantityController.isNotEmpty) {
      variationTotalQuantity = 0;
      for(int i=0; i<variationQuantityController.length; i++) {
        variationTotalQuantity = variationTotalQuantity + (int.tryParse(variationQuantityController[i].text) ?? 0);
      }
    }
    _totalQuantityController.text = variationTotalQuantity.toString();
    notifyListeners();
  }


  void setCurrentStock(String stock){
    _totalQuantityController.text = stock;
  }


}
