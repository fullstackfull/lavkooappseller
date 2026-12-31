import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:open_file_manager/open_file_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product_details/domain/services/product_details_service_interface.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';
import 'package:syriacosmeticsmanger/utill/only_https.dart';
import 'package:syriacosmeticsmanger/helper/product_helper.dart';
import 'package:syriacosmeticsmanger/helper/tells_what_was_not_read.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';

class ProductDetailsController extends ChangeNotifier with TellsWhatWasNotRead {

  final ProductDetailsServiceInterface productDetailsServiceInterface;
  ProductDetailsController({required this.productDetailsServiceInterface});

  bool _isLoading = false;
  bool get isLoading => _isLoading;
  Product? _productDetails;
  Product? get productDetails => _productDetails;
  bool _isDownloadLoading = false;
  bool get isDownloadLoading => _isDownloadLoading;

  Future<void> getProductDetails(int? productId) async {
    readsAgain();
    _isLoading = true;
    ApiResponse apiResponse = await productDetailsServiceInterface.getProductDetails(productId);
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      _productDetails = Product.fromJson(apiResponse.response!.data);
    } else {
      wasNotRead(apiResponse);
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Shows a product to buyers or hides it from them, and answers whether the server did so.
  Future<bool> productStatusOnOff(BuildContext context, int? productId, int status) async {
    final ApiResponse apiResponse = await productDetailsServiceInterface.productStatusOnOff(productId, status);
    final bool isDone = apiResponse.response != null && apiResponse.response!.statusCode == 200;
    if (isDone) {
      if (_productDetails?.id == productId) _productDetails!.status = status;
      showCustomSnackBarWidget(getTranslated('status_updated_successfully', Get.context!), Get.context!, isError: false);
      unawaited(getProductDetails(productId));
    } else {
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
    return isDone;
  }

  /// Takes back what the seller asked to change. The product stays as buyers see it.
  Future<void> takeBackTheChange(int? productId) async {
    final ApiResponse answer = await productDetailsServiceInterface.takeBackTheChange(productId);
    if (answer.response?.statusCode == 200) {
      showCustomSnackBarWidget(getTranslated('change_was_taken_back', Get.context!), Get.context!, isError: false);
    } else {
      ApiChecker.checkApi(answer);
    }
    await getProductDetails(productId);
  }

  Future<void> previewDownload({required String url, required String fileName, bool isIos = false}) async {
    _isDownloadLoading = true;
    notifyListeners();
    try {
      await _bringToThePhone(url: url, fileName: fileName, isIos: isIos);
    } on Exception {
      showCustomSnackBarWidget(getTranslated('product_download_failed', Get.context!), Get.context!);
    }
    _isDownloadLoading = false;
    notifyListeners();
  }

  Future<void> _bringToThePhone({required String url, required String fileName, required bool isIos}) async {
    var status = await Permission.storage.status;
    if (!status.isGranted) {
      await Permission.storage.request();
    }

    var selectedFolderType = AndroidFolderType.download;
    final subFolderPathCtrl = TextEditingController();


    List<String> fileTypes = [ '.txt', '.jpg', '.jpeg', '.png', '.gif', '.bmp', '.webp', '.mp3', '.wav', '.ogg', '.m4a', '.aac',
      '.mp4', '.avi', '.mkv', '.webm', '.3gp', '.pdf', '.doc'];

    if(isIos) {
      HttpClientResponse apiResponse = await productDetailsServiceInterface.previewDownload(url);
      if (apiResponse.statusCode == 200) {

        List<int> downloadData = [];
        Directory downloadDirectory;

        if (Platform.isIOS) {
          downloadDirectory = await getApplicationDocumentsDirectory();
        } else {
          downloadDirectory = Directory('/storage/emulated/0/Download');
          if (!await downloadDirectory.exists()) downloadDirectory = (await getExternalStorageDirectory())!;
        }

        String filePathName = "${downloadDirectory.path}/$fileName";
        File savedFile = File(filePathName);
        bool fileExists = await savedFile.exists();

        if (fileExists) {
          ScaffoldMessenger.of(Get.context!).showSnackBar(SnackBar(content: Text(getTranslated('file_already_downloaded', Get.context!) ?? '')));
        } else {
          apiResponse.listen((d) => downloadData.addAll(d), onDone: () {
            savedFile.writeAsBytes(downloadData);
          });
          showCustomSnackBarWidget(getTranslated('product_downloaded_successfully', Get.context!), Get.context!, isError: false);
          Navigator.of(Get.context!).pop();
        }
      } else {
        showCustomSnackBarWidget(getTranslated('product_download_failed', Get.context!), Get.context!);
        Navigator.of(Get.context!).pop();
      }
    } else {
      String? task;
      Directory downloadDirectory = Directory('/storage/emulated/0/Download');
      String filePathName = "${downloadDirectory.path}/$fileName";
      File savedFile = File(filePathName);
      bool fileExists = await savedFile.exists();

      if(fileExists) {
        showCustomSnackBarWidget(getTranslated('file_already_downloaded', Get.context!), Get.context!);
      } else{
        task  = await FlutterDownloader.enqueue(
          url: onlyHttps(url),
          savedDir: downloadDirectory.path,
          fileName: fileName,
          showNotification: true,
          saveInPublicStorage: true,
          openFileFromNotification: true,
        );

        if(task != null) {
          if(!fileTypes.contains(ProductHelper.getFileExtension(fileName))){
            showCustomSnackBarWidget(getTranslated('product_downloaded_successfully', Get.context!), Get.context!, isError: false);
            await openFileManager(
              androidConfig: AndroidConfig(
                folderType: selectedFolderType,
              ),
              iosConfig: IosConfig(
                folderPath: subFolderPathCtrl.text.trim(),
              ),
            );
          }else {
            Navigator.of(Get.context!).pop();
          }
        } else{
          showCustomSnackBarWidget(getTranslated('product_download_failed', Get.context!), Get.context!);
          Navigator.of(Get.context!).pop();
        }
      }
    }
  }
}
