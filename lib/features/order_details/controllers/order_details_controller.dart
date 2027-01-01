import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_downloader/flutter_downloader.dart';
import 'package:open_file/open_file.dart' show OpenFile;
import 'package:open_file_manager/open_file_manager.dart';
import 'package:path/path.dart' as path show join;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/helper/download_folder.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_breakdown_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_parcel_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/shipment_hold_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_setup_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/services/order_details_service_interface.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';
import 'package:syriacosmeticsmanger/helper/digital_file_address.dart';
import 'package:syriacosmeticsmanger/utill/only_https.dart';
import 'package:syriacosmeticsmanger/helper/tells_what_was_not_read.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';

class OrderDetailsController extends ChangeNotifier with TellsWhatWasNotRead {
  final OrderDetailsServiceInterface orderDetailsServiceInterface;
  OrderDetailsController({required this.orderDetailsServiceInterface});


  List<OrderDetailsModel>? _orderDetails;
  List<OrderDetailsModel>? get orderDetails => _orderDetails;
  List<String> _orderStatusList = [];
  List<String> get orderStatusList => _orderStatusList;
  String? _orderStatusType = '';
  String? get orderStatusType => _orderStatusType;
  File? _selectedFileForImport ;
  File? get selectedFileForImport =>_selectedFileForImport;
  bool _isLoading = false;
  bool get isLoading=> _isLoading;

  bool _isUploadLoading = false;
  bool get isUploadLoading=> _isUploadLoading;

  final bool _isUpdating = false;
  bool get isUpdating=> _isUpdating;

  bool _isDownloadLoading = false;
  bool get isDownloadLoading => _isDownloadLoading;
  int _downloadIndex = -1;
  int get downloadIndex => _downloadIndex;

  late OrderSetupModel orderSetupModel;

  bool _isInvoiceLoading = false;
  bool get isInvoiceLoading => _isInvoiceLoading;

  OrderBreakdownModel? _breakdown;
  OrderBreakdownModel? get breakdown => _breakdown;

  bool _isBreakdownLoading = false;
  bool get isBreakdownLoading => _isBreakdownLoading;

  List<ShipmentHoldModel> _shipmentHolds = const <ShipmentHoldModel>[];

  /// Why shipments of this order have not left (H1-04, H1-06). Empty when nothing is held, which is almost every order.
  List<ShipmentHoldModel> get shipmentHolds => _shipmentHolds;

  List<OrderParcelModel> _parcels = const <OrderParcelModel>[];

  /// The parcels the platform sends for this order. Empty where it sends none, and on a server that does not tell.
  List<OrderParcelModel> get parcels => _parcels;


  Future<void> getOrderDetails(String orderID) {
    _orderDetails = null;
    return readOrderAgain(orderID);
  }

  /// Reads the order that is on the page once more. What is there stays until the answer comes.
  Future<void> readOrderAgain(String orderID) async {
    readsAgain();
    ApiResponse apiResponse = await orderDetailsServiceInterface.getOrderDetails(orderID);
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      _orderDetails = [];
      apiResponse.response!.data.forEach((order) => _orderDetails!.add(OrderDetailsModel.fromJson(order)));
      initOrderStatusList(_orderDetails?[0].order?.shippingResponsibility ?? '');
    } else {
      wasNotRead(apiResponse);
    }
    notifyListeners();
  }


  /// What the order is worth to this seller, and every recorded event on it.
  ///
  /// Fetched separately from the order itself so a slow or failing breakdown
  /// never keeps the order screen from rendering — the seller still needs to see
  /// the order, and the earnings section can say it could not be loaded.
  Future<void> getOrderBreakdown(String orderID) async {
    _isBreakdownLoading = true;
    notifyListeners();

    final ApiResponse apiResponse = await orderDetailsServiceInterface.getOrderBreakdown(orderID);
    if (apiResponse.response?.statusCode == 200 && apiResponse.response?.data is Map) {
      _breakdown = OrderBreakdownModel.fromJson(Map<String, dynamic>.from(apiResponse.response!.data));
    } else {
      _breakdown = null;
      ApiChecker.checkApi(apiResponse);
    }

    _isBreakdownLoading = false;
    notifyListeners();
  }

  /// Why a shipment of this order has not left.
  ///
  /// Asked separately from the order itself, like the breakdown, so a slow or failing answer never keeps the order screen from rendering:
  /// the seller still needs to see the order. A failure leaves the list empty and shows nothing rather than an error on a screen the
  /// seller opened to look at something else -- a held shipment is unusual, and an unanswered question about one is not news.
  Future<void> getShipmentHolds(String orderID) async {
    final ApiResponse apiResponse = await orderDetailsServiceInterface.getShipmentHolds(orderID);

    _shipmentHolds = apiResponse.response?.statusCode == 200
        ? ShipmentHoldModel.listFrom(apiResponse.response?.data)
        : const <ShipmentHoldModel>[];

    notifyListeners();
  }

  /// The parcels of this order. Asked apart and silent when it fails, like the holds: the order is read without them.
  Future<void> getParcels(String orderID) async {
    final ApiResponse apiResponse = await orderDetailsServiceInterface.getParcels(orderID);
    if (!isAbout(int.tryParse(orderID))) return;

    _parcels = apiResponse.response?.statusCode == 200
        ? OrderParcelModel.listFrom(apiResponse.response?.data)
        : const <OrderParcelModel>[];

    notifyListeners();
  }

  void initOrderStatusList(String type) async {
    ApiResponse apiResponse = await orderDetailsServiceInterface.getOrderStatusList(type);
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      _orderStatusList =[];
      _orderStatusList.addAll(apiResponse.response!.data);
      _orderStatusType = apiResponse.response!.data[0];
    } else {
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
  }

  void setSelectedFileName(File? fileName){
    _selectedFileForImport = fileName;
    notifyListeners();
  }

  Future<ApiResponse> uploadReadyAfterSellDigitalProduct(BuildContext context, File? digitalProductAfterSellFile, String token, String orderId) async {
    _isUploadLoading = true;
    notifyListeners();
    ApiResponse  response = await orderDetailsServiceInterface.uploadAfterSellDigitalProduct(digitalProductAfterSellFile, token, orderId);
    if(response.response?.statusCode == 200) {
      _selectedFileForImport = null;
      showCustomSnackBarWidget(getTranslated("digital_product_uploaded_successfully", Get.context!), Get.context!, isError: false);
    } else if (response.response == null) {
      ApiChecker.checkApi(response);
    } else {
      ApiChecker.checkUpload(response.response!.statusCode ?? 0, '${response.response!.data}');
    }
    _isUploadLoading = false;
    notifyListeners();
    return response;
  }

  BillingAddressData getAddressForMap(BillingAddressData shipping, BillingAddressData? billing) {
    if(shipping.latitude != null && shipping.longitude != null) {
      return shipping;
    } else if (billing?.latitude != null && billing?.longitude != null) {
      return billing!;
    }else {
      return shipping;
    }
  }



  Future<Uint8List> convertAssetToUnit8List(String imagePath, {int width = 50}) async {
    ByteData data = await rootBundle.load(imagePath);
    Codec codec = await instantiateImageCodec(data.buffer.asUint8List(), targetWidth: width);
    FrameInfo fi = await codec.getNextFrame();
    return (await fi.image.toByteData(format: ImageByteFormat.png))!.buffer.asUint8List();
  }

  void productDownload({required String url, required String fileName, required int index, bool isIos = false}) async {
    // A file the platform cannot address answers no address at all, and one screen used to hand the downloader the word "null"
    // as a URL. There is nothing to fetch, so say so instead of failing on a malformed address (K-17).
    if (DigitalFileAddress.of(url) == null) {
      showCustomSnackBarWidget(getTranslated('product_download_failed', Get.context!), Get.context!);
      return;
    }

    // A private digital file is streamed by an authenticated route of this app, so the fetch carries the seller's credential.
    // A public storage address, and any other host, is given none.
    final Map<String, String> downloadHeaders = orderDetailsServiceInterface.downloadHeaders(url);

    _isDownloadLoading = true;
    _downloadIndex = index;
    notifyListeners();

    var status = await Permission.storage.status;
    if (!status.isGranted) {
      await Permission.storage.request();
    }

    var selectedFolderType = AndroidFolderType.download;
    final subFolderPathCtrl = TextEditingController();


    List<String> fileTypes = [ '.txt', '.jpg', '.jpeg', '.png', '.gif', '.bmp', '.webp', '.mp3', '.wav', '.ogg', '.m4a', '.aac',
      '.mp4', '.avi', '.mkv', '.webm', '.3gp', '.pdf', '.doc'];

    if(isIos) {
      HttpClientResponse apiResponse = await orderDetailsServiceInterface.productDownload(url);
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
          _isDownloadLoading = false;
        } else {
          apiResponse.listen((d) => downloadData.addAll(d), onDone: () {
            savedFile.writeAsBytes(downloadData);
          });
          showCustomSnackBarWidget(getTranslated('product_downloaded_successfully', Get.context!), Get.context!, isError: false);

          _isDownloadLoading = false;
          Navigator.of(Get.context!).pop();
        }
      } else {
        _isDownloadLoading = false;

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
          headers: downloadHeaders,
          savedDir: downloadDirectory.path,
          fileName: fileName,
          showNotification: true,
          saveInPublicStorage: true,
          openFileFromNotification: true,
        );

        if(task != null) {
          if(!fileTypes.contains(getFileExtension(fileName))){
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
            // Navigator.of(Get.context!).pop();
          }
        } else{
          showCustomSnackBarWidget(getTranslated('product_download_failed', Get.context!), Get.context!);
          // Navigator.of(Get.context!).pop();
        }
      }
      _isDownloadLoading = false;
    }
    notifyListeners();
  }


  String getFileExtension(String fileName) {
    if (fileName.contains('.')) {
      return '.${fileName.split('.').last}';
    }
    return '';
  }


  /// Whether what is held here is the order [orderID], and not one that was opened over its page.
  bool isAbout(int? orderID) {
    final int? held = _orderDetails?.firstOrNull?.order?.id;
    return held == null || orderID == null || held == orderID;
  }

  /// Lets go of an order whose page is closed. Nobody is told: there is no page left that shows it.
  void emptyOrderDetails() {
    _breakdown = null;
    _shipmentHolds = const <ShipmentHoldModel>[];
    _parcels = const <OrderParcelModel>[];
    _orderDetails = null;
  }


  /// The server refuses some changes with a 202, and some with a 200 and `success: 0`, each beside its reason.
  String? _refusalOf(ApiResponse answer) {
    final dynamic told = answer.response!.data;
    if (answer.response!.statusCode == 200 && !(told is Map && told['success'] == 0)) return null;

    return told is Map && told['message'] is String ? told['message'] as String : getTranslated('something_went_wrong', Get.context!);
  }

  /// Tells the seller what the server said to it, and answers whether it was taken.
  Future<bool> setUpOrder({required OrderSetupModel orderSetupModel}) async {
    _isLoading = true;
    notifyListeners();
    bool isTaken = false;
    ApiResponse apiResponse = await orderDetailsServiceInterface.setUpOrder(orderSetupModel);
    if (apiResponse.response != null) {
      final String? refusal = _refusalOf(apiResponse);
      isTaken = refusal == null;
      showCustomSnackBarWidget(refusal ?? getTranslated('updated_successfully', Get.context!), Get.context!,
        isToaster: refusal == null, isError: refusal != null, sanckBarType: refusal == null ? SnackBarType.success : SnackBarType.error);

      await _readWhatChanged(orderSetupModel.orderId.toString());
    } else {
      ApiChecker.checkApi(apiResponse);
    }
    _isLoading = false;
    notifyListeners();
    return isTaken;
  }

  /// The order and its list as they are now, for whoever changed one of them.
  Future<void> _readWhatChanged(String orderID) async {
    await Future.wait(<Future<void>>[readOrderAgain(orderID), getOrderBreakdown(orderID)]);
    _readTheListAgain();
  }

  void _readTheListAgain() {
    final OrderController orders = Provider.of<OrderController>(Get.context!, listen: false);
    orders.readAgain();
    orders.movedOn.value++;
  }

  /// Moves [order] to [status]. Answers why the server refused, or nothing when it is done: the sheet that asked tells it.
  Future<String?> moveOrder(Order order, String status) async {
    _isLoading = true;
    notifyListeners();
    final ApiResponse answer = await orderDetailsServiceInterface.setUpOrder(
        OrderSetupModel(orderId: order.id, orderStatus: status, paymentStatus: order.paymentStatus));
    final String? refusal = answer.response != null ? _refusalOf(answer) : ApiChecker.reasonOf(answer);

    if (refusal == null) {
      _orderDetails == null ? _readTheListAgain() : await _readWhatChanged(order.id.toString());
    }
    _isLoading = false;
    notifyListeners();
    return refusal;
  }

  void initializeOrderSetupModel({required Order? order}){
    orderSetupModel = OrderSetupModel(orderId: order?.id, paymentStatus: order?.paymentStatus, orderStatus: order?.orderStatus);
  }


  Future <ApiResponse> getOrderInvoice(String orderID, context) async {
    _isInvoiceLoading = true;
    notifyListeners();
    ApiResponse apiResponse = await orderDetailsServiceInterface.getOrderInvoice(orderID);
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      await requestPermissions();
      final Directory downloadsDirectory = await downloadFolder();
      List<int> intList = List<int>.from(apiResponse.response!.data);

      String fileName = '$orderID.pdf';
      var filePath = path.join(downloadsDirectory.path, '$orderID.pdf');

      int fileCounter = 1;

      while (await File(filePath).exists()) {
        fileName = '$orderID($fileCounter).pdf';
        filePath = path.join(downloadsDirectory.path, fileName);
        fileCounter++;
      }

      final file = File(filePath);
      await file.writeAsBytes(intList);
      await OpenFile.open(filePath);
      showCustomSnackBarWidget(getTranslated('invoice_downloaded_successfully', context), Get.context!, sanckBarType : SnackBarType.success);
    } else {
      showCustomSnackBarWidget(getTranslated('invoice_download_failed', context), Get.context!, sanckBarType: SnackBarType.error);
    }
    _isInvoiceLoading = false;
    notifyListeners();
    return apiResponse;
  }


  Future<void> requestPermissions() async {
    var status = await Permission.storage.status;
    if (!status.isGranted) {
      await Permission.storage.request();
    }
  }


}
