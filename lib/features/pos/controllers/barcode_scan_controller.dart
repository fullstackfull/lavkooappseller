import 'package:barcode_scan2/model/android_options.dart';
import 'package:barcode_scan2/model/scan_options.dart';
import 'package:barcode_scan2/model/scan_result.dart';
import 'package:barcode_scan2/platform_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/product_barcode_formats.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/product_scan_refusal_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/services/cart_service_interface.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/ambiguous_code_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/put_on_the_bill.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/screens/product_list_screen.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';



Widget _productListPage(BuildContext context) => const ProductListMenuScreen();

class BarcodeScanController extends ChangeNotifier{
  final CartServiceInterface cartServiceInterface;
  final WidgetBuilder productListPage;
  BarcodeScanController({required this.cartServiceInterface, this.productListPage = _productListPage});


  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Product? _scanProduct ;
  Product? get scanProduct=>_scanProduct;



  Future<void> scanProductBarCode(BuildContext context) async{
    final String? code = await readACode(context);
    // Whoever closes the camera without a code looks for no product.
    if(code == null || code.isEmpty) return;

    await getProductFromScan(Get.context!, code);
  }


  /// What the camera read, or nothing where it was closed or may not be used.
  static Future<String?> readACode(BuildContext context) async {
    try{
      final ScanResult result = await BarcodeScanner.scan(
        options: ScanOptions(
          strings: <String, String>{
            for(final String word in const <String>['cancel', 'flash_on', 'flash_off']) word: getTranslated(word, context)!,
          },
          restrictFormat: productBarcodeFormats,
          useCamera: -1,
          autoEnableFlash: false,
          android: const AndroidOptions(
            aspectTolerance: 0.00,
            useAutoFocus: true,
          ),
        ),
      );

      return result.rawContent;
    } on PlatformException catch (refusal) {
      _tellTheCameraIsClosed(refusal);

      return null;
    }
  }

  static void _tellTheCameraIsClosed(PlatformException refusal) {
    final BuildContext? navigatorContext = Get.context;
    if(navigatorContext == null) return;

    showCustomSnackBarWidget(
      getTranslated(refusal.code == BarcodeScanner.cameraAccessDenied ? 'camera_may_not_be_used' : 'something_went_wrong', navigatorContext),
      navigatorContext,
      sanckBarType: SnackBarType.warning,
    );
  }

  Future<void> getProductFromScan(BuildContext context, String? productCode, {String? country}) async {
    _isLoading = true;
    ApiResponse response = await cartServiceInterface.getProductFromScan(productCode, country: country);

    if(_foundNoProduct(response)) {
      _tellNoProductWasFound();
    }else if(response.response?.statusCode == 200) {
      _scanProduct = Product.fromJson(response.response!.data);
      putOnTheBill(Get.context!, _scanProduct!);
    }else if(response.error is AmbiguousScanCodeError) {
      _askWhichProduct(productCode, response.error as AmbiguousScanCodeError, countryWasChosen: country != null);
    }else if(response.error is ScanCountryRefusedError) {
      _explainRefusedCountry(response.error as ScanCountryRefusedError);
    }else {
      ApiChecker.checkApi( response);
    }
    _isLoading = false;
    notifyListeners();
  }

  /// A code that no product of the market answers to is a 200 with an empty list, where a product is an object.
  bool _foundNoProduct(ApiResponse response) => response.response?.statusCode == 200 && response.response?.data is! Map;

  void _tellNoProductWasFound() {
    final BuildContext? navigatorContext = Get.context;
    if(navigatorContext == null) {
      return;
    }

    showCustomSnackBarWidget(getTranslated('product_not_found', navigatorContext), navigatorContext, sanckBarType: SnackBarType.error);
  }

  /// No product is picked for the seller: the sheet lists the candidates and the seller decides.
  void _askWhichProduct(String? productCode, AmbiguousScanCodeError ambiguity, {required bool countryWasChosen}) {
    final BuildContext? navigatorContext = Get.context;
    if(navigatorContext == null) {
      return;
    }

    showAmbiguousCodeSheet(
      context: navigatorContext,
      candidates: ambiguity.candidates,
      canChooseCountry: ambiguity.spansCountries && !countryWasChosen,
      onCountryChosen: (String countryCode) => getProductFromScan(navigatorContext, productCode, country: countryCode),
      onOpenProductList: () => Navigator.of(navigatorContext).push(MaterialPageRoute(builder: productListPage)),
    );
  }

  /// Asking again would change nothing, so the seller is told and the scan ends.
  void _explainRefusedCountry(ScanCountryRefusedError refusal) {
    final BuildContext? navigatorContext = Get.context;
    if(navigatorContext == null) {
      return;
    }

    showCustomSnackBarWidget(
      refusal.serverMessage ?? getTranslated('scan_market_unavailable', navigatorContext),
      navigatorContext,
      sanckBarType: SnackBarType.error,
    );
  }

}