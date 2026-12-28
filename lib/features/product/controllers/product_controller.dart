
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/brand_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/filter_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/srock_limit_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/services/product_service_interface.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/top_selling_product_model.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';
import 'package:syriacosmeticsmanger/helper/tells_what_was_not_read.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';


class ProductController extends ChangeNotifier with TellsWhatWasNotRead {
  final ProductServiceInterface productServiceInterface;
  ProductController({required this.productServiceInterface});

  /// The lists that can be left unread, by the name each is asked for with.
  static const String ofTheShop = 'products of the shop';
  static const String runningLow = 'products that run low';
  static const String bestSelling = 'products that sell best';
  static const String bestRated = 'products that are rated best';

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  ProductModel? _stockOutProducts;
  ProductModel? get stockOutProducts => _stockOutProducts;
  ProductModel? _mostPopularProducts;
  ProductModel? get mostPopularProducts => _mostPopularProducts;
  List<Product> _posProductList = [];
  TopSellingProductModel? _topSellingProductModel;
  TopSellingProductModel? get topSellingProductModel => _topSellingProductModel;
  List<Product>? get mostPopularProductList => _mostPopularProducts?.products;
  List<Product>? get stockOutProductList => _stockOutProducts?.products;
  List<Product> get posProductList => _posProductList;
  ProductModel? _posProductModel;
  ProductModel? get posProductModel => _posProductModel;
  int? get stockOutProductPageSize => _stockOutProducts?.totalSize;
  int? _variantIndex;
  List<int>? _variationIndex;
  int? get variantIndex => _variantIndex;
  List<int>? get variationIndex => _variationIndex;
  int? _quantity = 0;
  int? get quantity => _quantity;

  int? _digitalVariationIndex = 0;
  int? get digitalVariationIndex => _digitalVariationIndex;

  int? _digitalVariationSubindex = 0;
  int? get digitalVariationSubindex => _digitalVariationSubindex;

  ProductModel? _sellerProductModel;
  ProductModel? get sellerProductModel => _sellerProductModel;

  StockLimitStatus? _stockLimitStatus;
  StockLimitStatus? get stockLimitStatus => _stockLimitStatus;

  bool _showCookies = true;
  bool get showCookies => _showCookies;

  List<BrandModel>? _brandList;
  List<BrandModel>? get brandList => _brandList;

  int? _brandIndex;
  int? get brandIndex => _brandIndex;

  bool _isUpdateQuantity = true;
  bool get isUpdateQuantity => _isUpdateQuantity;

  bool _isFilterApplied = true;
  bool get isFilterApplied => _isFilterApplied;


  /// What the list of the shop is narrowed to and in what order it stands. Every page of it is asked for with this
  /// and with the words that are searched for.
  FilterModel filterModel = FilterModel();
  String _searched = '';
  String get searched => _searched;


  void initData(Product product, int? minimumOrderQuantity, BuildContext context) {
    _variantIndex = 0;
    _quantity = 1;
    _variationIndex = [];
    for (int i= 0; i<= product.choiceOptions!.length; i++) {
      _variationIndex!.add(0);
    }
  }

  void setQuantity(int value, {bool isUpdate = true}) async {
    _quantity = value;

    if(isUpdate) {
      notifyListeners();
    }
  }

  void setCartVariantIndex(int? minimumOrderQuantity,int index, BuildContext context) {
    _variantIndex = index;
    _quantity = 1;
    _isUpdateQuantity = true;
    notifyListeners();
  }

  void setCartVariationIndex(int? minimumOrderQuantity, int index, int i, BuildContext context) {
   _variationIndex![index] = i;
    _quantity = 1;
    _isUpdateQuantity = true;
    notifyListeners();
  }


  Future <void> getSellerProductList(String sellerId, int offset, String languageCode,String search, {FilterModel? filterSearchModel}) async {
    if(offset == 1) {
      _sellerProductModel = null;

      if(filterSearchModel?.reload ?? false) {
        notifyListeners();
      }
    }
    await _readProducts(sellerId, offset, languageCode, search, filterSearchModel);
  }

  int _lastAsked = 0;

  Future<void> _readProducts(String sellerId, int offset, String languageCode, String search, FilterModel? filter) async {
    readsAgain(ofTheShop);
    final int asked = ++_lastAsked;
    final ApiResponse apiResponse = await productServiceInterface.getSellerProductList(
      sellerId: sellerId, offset: offset, languageCode: languageCode, search: search, filterModel: filter,
    );
    // The answer to a question that another one has overtaken.
    if(asked != _lastAsked) return;

    if(apiResponse.response?.statusCode == 200) {
      _sellerProductModel = _withPage(_sellerProductModel, ProductModel.fromJson(apiResponse.response?.data, fromGetProducts: true), offset);
    } else {
      wasNotRead(apiResponse, ofTheShop);
    }
    _isLoading = false;
    notifyListeners();
  }

  /// A page of a list, laid behind those that were read before it.
  ProductModel? _withPage(ProductModel? read, ProductModel page, int offset) {
    if(offset == 1) return page..offset = offset;
    read?.products?.addAll(page.products ?? []);
    read?.offset = offset;
    read?.totalSize = page.totalSize;
    return read;
  }

  /// The products of the shop from their first page: with other words or another filter, where they are given.
  Future<void> showProducts(BuildContext context, {String? searched, FilterModel? filter}) {
    _searched = searched ?? _searched;
    filterModel = filter ?? filterModel;

    return getSellerProductList(_sellerOf(context), 1, LocalizationController.apiLanguageCode(context), _searched,
        filterSearchModel: filterModel.copyWith(reload: true));
  }

  /// One page of the list that is shown. Its first page leaves what is shown in its place until the answer comes.
  Future<void> readPageOfProducts(BuildContext context, int page) =>
      _readProducts(_sellerOf(context), page, LocalizationController.apiLanguageCode(context), _searched, filterModel);

  String _sellerOf(BuildContext context) => '${Provider.of<ProfileController>(context, listen: false).userId}';

  List<int?> _cartQuantity = [];
  List<int?> get cartQuantity => _cartQuantity;

  List<String> _posSelectedCategoryIds = [];
  List<String> get posSelectedCategoryIds => _posSelectedCategoryIds;

  Future <void> getPosProductList(int offset, BuildContext context,List <String> id, {bool reload = true}) async {
    _isLoading = true;
    if(offset == 1) {
      // Committed before the request goes out, so pagination, live search and
      // pull-to-refresh repeat the same query instead of dropping the filter.
      _posSelectedCategoryIds = List<String>.from(id);
      _isFilterApplied = id.isNotEmpty;
    }
      ApiResponse apiResponse = await productServiceInterface.getPosProductList(offset, id);
      if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
        final ProductModel page = ProductModel.fromJson(apiResponse.response!.data);
        if(offset == 1 ) {
          _cartQuantity = [];
          _posProductModel = page;
        }else{
          _posProductModel!.totalSize = page.totalSize;
          _posProductModel!.offset = page.offset;
          _posProductModel!.products!.addAll(page.products ?? []);
        }
        for(int i = 0; i< _posProductModel!.products!.length; i++){
          _cartQuantity.add(0);
        }
        _isLoading = false;
      } else {
        _isLoading = false;
        ApiChecker.checkApi(apiResponse);
      }
      notifyListeners();

  }


  void clearPosProducts() {
    _posProductModel = null;
    _posProductList = [];
    _cartQuantity = [];
    notifyListeners();
  }

  void isFilterReset(bool isReset){
    _isFilterApplied = isReset;
    notifyListeners();
  }


  void setCartQuantity(int? quantity, int index){
    _cartQuantity[index] = quantity;
  }

  bool _showDialog = false;
  bool get showDialog=> _showDialog;

  void shoHideDialog(bool showDialog, {bool notify = true}){
    _showDialog = showDialog;
    if(notify){
      notifyListeners();
    }
  }

  Future <void> getSearchedPosProductList(BuildContext context, String search, List<String> ids, {bool filter = false}) async {
    if(!filter){
      shoHideDialog(true);
    }

      ApiResponse apiResponse = await productServiceInterface.getSearchedPosProductList(search, ids);
      if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
        _posProductList = [];
        _posProductList.addAll(ProductModel.fromJson(apiResponse.response!.data).products!);

      } else {
        ApiChecker.checkApi(apiResponse);
      }
      notifyListeners();
  }


  Future<void> getStockOutProductList(int offset, String languageCode, {bool reload = false}) async {
    if(reload){
      _stockOutProducts = null;
      notifyListeners();
    }
    if(_isRead(_stockOutProducts, offset)) return;

    readsAgain(runningLow);
    final ApiResponse apiResponse = await productServiceInterface.getStockLimitedProductList(offset,languageCode);
    if (apiResponse.response?.statusCode == 200) {
      _stockOutProducts = _withPage(_stockOutProducts, ProductModel.fromJson(apiResponse.response!.data), offset);
    } else {
      wasNotRead(apiResponse, runningLow);
    }
    _isLoading = false;
    notifyListeners();
  }

  /// The first page is always read again; one behind it only once.
  bool _isRead(ProductModel? read, int page) => page > 1 && (read?.offset ?? 0) >= page;

  Future<void> getMostPopularProductList(int offset, BuildContext context, String languageCode, {bool reload = false}) async {
    if(reload){
      _mostPopularProducts = null;
      notifyListeners();
    }
    if(_isRead(_mostPopularProducts, offset)) return;

    readsAgain(bestRated);
    final ApiResponse apiResponse = await productServiceInterface.getMostPopularProductList(offset,languageCode);
    if (apiResponse.response?.statusCode == 200) {
      _mostPopularProducts = _withPage(_mostPopularProducts, ProductModel.fromJson(apiResponse.response!.data), offset);
    } else {
      wasNotRead(apiResponse, bestRated);
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> getTopSellingProductList(int offset, BuildContext context, String languageCode, {bool reload = false}) async {
    if(reload) {
      _topSellingProductModel = null;
      notifyListeners();
    }

      readsAgain(bestSelling);
      ApiResponse apiResponse = await productServiceInterface.getTopSellingProductList(offset,languageCode);
      if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
        final TopSellingProductModel topSellingPage = TopSellingProductModel.fromJson(apiResponse.response!.data);
        if(offset == 1 ){
          _topSellingProductModel = topSellingPage;
        }else{
          _topSellingProductModel!.totalSize = topSellingPage.totalSize;
          _topSellingProductModel!.offset = topSellingPage.offset;
          _topSellingProductModel!.products!.addAll(topSellingPage.products ?? []);
        }
        _isLoading = false;
      } else {
        wasNotRead(apiResponse, bestSelling);
      }
      notifyListeners();
  }

  /// The page of a product was asked to show it to buyers or to hide it, so the list knows it too.
  void productWasShownOrHidden(int? id, int status) {
    for (final Product product in _sellerProductModel?.products ?? <Product>[]) {
      if (product.id == id) product.status = status;
    }
    notifyListeners();
  }

  /// Takes a product out of the shop. Answers nothing when it is gone, and otherwise why it was refused.
  Future<String?> deleteProduct(int? productID) async {
    final ApiResponse response = await productServiceInterface.deleteProduct(productID);

    return response.response?.statusCode == 200 ? null : ApiChecker.reasonOf(response);
  }


  Future<void> getStockLimitStatus(BuildContext context) async {
    ApiResponse response = await productServiceInterface.getStockLimitStatus();
    if(response.response?.statusCode == 200) {
      _stockLimitStatus = StockLimitStatus.fromJson(response.response!.data);
    }else {
      ApiChecker.checkApi(response);
    }
    notifyListeners();
  }

  void clearStockLimitStatus() {
    _stockLimitStatus = null;
    notifyListeners();
  }

  bool isShowCookies() {
    return productServiceInterface.isShowCookies();
  }


  Future<void> setShowCookies() {
    _showCookies = false;
    notifyListeners();
    return productServiceInterface.setIsShowCookies();
  }


  void setShowCookie(bool isShow,{bool notify = false}) {
    _showCookies = isShow;
    if(notify){
      notifyListeners();
    }
  }

  Future<void> removeCookies() {
    return productServiceInterface.removeShowCookies();
  }

  void setDigitalVariationIndex(int? minimumOrderQuantity, int index, int subIndex, BuildContext context) {
    _quantity = 1;
    _digitalVariationIndex = index;
    _digitalVariationSubindex = subIndex;
    _isUpdateQuantity = true;
    notifyListeners();
  }

  void initDigitalVariationIndex() {
    _digitalVariationIndex = 0;
    _digitalVariationSubindex = 0;
  }


  ///Move to Add Product Directory
  Future<void> getBrandList(BuildContext context, String language) async {
    ApiResponse response = await productServiceInterface.getBrandList(language);
    if (response.response?.statusCode == 200) {
      _brandList = [];
      response.response!.data.forEach((brand) => _brandList!.add(BrandModel.fromJson(brand)));
    } else {
      ApiChecker.checkApi(response);
    }

    notifyListeners();
  }


  void setBrandIndex(int? index, bool notify) {
    _brandIndex = index;
    if(notify) {
      notifyListeners();
    }
  }


  void updateQuantity(bool value, {bool isUpdate = true}) {
    _isUpdateQuantity = value;
    if(isUpdate){
      notifyListeners();
    }
  }


  void setAiBrandIndex(int? brandId) {
    if(_brandList != null && _brandList!.isNotEmpty && brandId != null) {
      for(int i =0; i< _brandList!.length; i++) {
        if(brandList?[i].id == brandId) {
          _brandIndex = i+2;
        }
      }
    }
  }


  void clearFilterData(){
    filterModel = FilterModel();
    _searched = '';
  }

}
