import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/data/model/response/response_model.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/collected_cash_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_body.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_detail_model.dart'
    as d;
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_earning_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_order_history_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_review_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_withdraw_detail_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_withdraw_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/order_history_log_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/services/delivery_service_interface.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/helper/image_size_checker.dart';
import 'package:syriacosmeticsmanger/helper/tells_what_was_not_read.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class DeliveryManController extends ChangeNotifier with TellsWhatWasNotRead {
  final DeliveryServiceInterface deliveryServiceInterface;
  DeliveryManController({required this.deliveryServiceInterface});
  List<DeliveryManModel>? _deliveryManList;
  List<DeliveryManModel>? get deliveryManList => _deliveryManList;
  List<DeliveryMan>? _topDeliveryManList;
  List<DeliveryMan>? get topDeliveryManList => _topDeliveryManList;
  List<DeliveryMan>? _listOfDeliveryMan;
  List<DeliveryMan>? get listOfDeliveryMan => _listOfDeliveryMan;

  /// How many riders the list has in all, and the page of it that was read last.
  int _ridersInAll = 0;
  int get ridersInAll => _ridersInAll;
  int _pageOfRiders = 1;
  int get pageOfRiders => _pageOfRiders;
  int? _deliveryManIndex = 0;
  int? get deliveryManIndex => _deliveryManIndex;
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  String? _addOrderStatusErrorText;
  String? get addOrderStatusErrorText => _addOrderStatusErrorText;
  List<int?> _deliveryManIds = [];
  List<int?> get deliveryManIds => _deliveryManIds;
  d.DeliveryManDetailsModel? _deliveryManDetails;
  d.DeliveryManDetailsModel? get deliveryManDetails => _deliveryManDetails;
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  TextEditingController identityNumber = TextEditingController();
  TextEditingController addressController = TextEditingController();
  FocusNode firstNameNode = FocusNode();
  FocusNode lastNameNode = FocusNode();
  FocusNode emailNode = FocusNode();
  FocusNode phoneNode = FocusNode();
  FocusNode passwordNode = FocusNode();
  FocusNode confirmPasswordNode = FocusNode();
  FocusNode identityNumberNode = FocusNode();
  FocusNode addressNode = FocusNode();
  XFile? _profileImage;
  XFile? get profileImage => _profileImage;
  XFile? _identityImage;
  XFile? get identityImage => _identityImage;
  List<XFile?> _identityImages = [];
  List<XFile?> get identityImages => _identityImages;
  // List<Order> _deliverymanOrderList = [];
  // List<Order> get deliverymanOrderList => _deliverymanOrderList;

  DeliveryManOrderHistoryModel? _deliverymanOrderList;
  DeliveryManOrderHistoryModel? get deliverymanOrderList =>
      _deliverymanOrderList;

  DeliveryManEarningModel? _deliveryManEarning;
  DeliveryManEarningModel? get deliveryManEarning => _deliveryManEarning;
  final List<Earning> _earningList = [];
  List<Earning> get earningList => _earningList;
  List<OrderHistoryLogModel>? _changeLogList;
  List<OrderHistoryLogModel>? get changeLogList => _changeLogList;
  final List<String> _deliveryTypeList = [
    'select_delivery_type',
    'by_self_delivery_man',
    'by_third_party_delivery_service'
  ];
  List<String> get deliveryTypeList => _deliveryTypeList;
  List<Withdraws> _withdrawList = [];
  List<Withdraws> get withdrawList => _withdrawList;
  int _withdrawsInAll = 0;
  int get withdrawsInAll => _withdrawsInAll;
  int _pageOfWithdraws = 1;
  int get pageOfWithdraws => _pageOfWithdraws;

  /// How many riders wait for the answer to what they asked to be paid; nothing until it was read.
  int? _withdrawsThatWait;
  int? get withdrawsThatWait => _withdrawsThatWait;
  List<DeliveryManReview> _deliveryManReviewList = [];
  List<DeliveryManReview> get deliveryManReviewList => _deliveryManReviewList;

  /// The page of the reviews that was read last, with their average and how many there are in all.
  DeliveryManReviewModel? _judged;
  DeliveryManReviewModel? get judged => _judged;
  Details? _details;
  Details? get details => _details;
  int _selectedDeliveryTypeIndex = 0;
  int get selectedDeliveryTypeIndex => _selectedDeliveryTypeIndex;

  final TextEditingController _deliveryManChargeTextEditingController =
      TextEditingController();
  TextEditingController get deliveryManChargeTextEditingController =>
      _deliveryManChargeTextEditingController;
  final TextEditingController _expectedDeliveryDateTextEditingController =
      TextEditingController();
  TextEditingController get expectedDeliveryDateTextEditingController =>
      _expectedDeliveryDateTextEditingController;
  final TextEditingController _thirdPartyShippingNameTextEditingController =
      TextEditingController();
  TextEditingController get thirdPartyShippingNameTextEditingController =>
      _thirdPartyShippingNameTextEditingController;
  final TextEditingController
      _thirdPartyShippingTrackingIdTextEditingController =
      TextEditingController();
  TextEditingController get thirdPartyShippingTrackingIdTextEditingController =>
      _thirdPartyShippingTrackingIdTextEditingController;

  void pickImage(bool isProfile, bool isRemove) async {
    if (isRemove) {
      _profileImage = null;
      _identityImages = [];
    } else {
      if (isProfile) {
        XFile? profileImage = await ImageValidationHelper.validateAndPickImage(
            source: ImageSource.gallery, context: Get.context!);

        if (profileImage != null) {
          _profileImage = profileImage;
        }
      } else {
        _identityImage = await ImageValidationHelper.validateAndPickImage(
          source: ImageSource.gallery,
          context: Get.context!,
        );

        if (_identityImage != null) {
          _identityImages.add(_identityImage);
        }
      }
    }
    notifyListeners();
  }

  void removeImage(int index) {
    _identityImages.removeAt(index);
    notifyListeners();
  }

  int _selectionTabIndex = 1;
  int get selectionTabIndex => _selectionTabIndex;
  void setIndexForTabBar(int index, {bool isNotify = true}) {
    _selectionTabIndex = index;
    if (isNotify) {
      notifyListeners();
    }
  }

  Future<void> getDeliveryManList(Order? orderModel) async {
    _deliveryManIds = [];
    _deliveryManIds.add(0);
    _deliveryManIndex = 0;
    ApiResponse apiResponse =
        await deliveryServiceInterface.getDeliveryManList();
    _deliveryManList = [];
    // A failed call has no response to read. The service has already reported
    // it; dereferencing it here turned that handled error into a crash.
    if (apiResponse.response != null) {
      apiResponse.response!.data.forEach((deliveryMan) =>
          _deliveryManList!.add(DeliveryManModel.fromJson(deliveryMan)));
      for (int index = 0; index < _deliveryManList!.length; index++) {
        _deliveryManIds.add(_deliveryManList![index].id);
      }
    }

    // The rider of an order can be one the shop has no more, or one of the platform: the list then stands at "choose".
    final int riderAt = deliveryManIds
        .indexOf(int.tryParse('${orderModel?.deliveryManId}') ?? 0);
    setDeliverymanIndex(riderAt < 0 ? 0 : riderAt, false);

    notifyListeners();
  }

  Future<void> deliveryManListURI(int offset, String search,
      {bool reload = true, bool isUpdate = false}) async {
    if (offset == 1) {
      _listOfDeliveryMan = null;
      readsAgain('riders');

      if (isUpdate) {
        notifyListeners();
      }
    }
    ApiResponse apiResponse =
        await deliveryServiceInterface.deliveryManList(offset, search);
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      final TopDeliveryManModel page =
          TopDeliveryManModel.fromJson(apiResponse.response!.data);
      _listOfDeliveryMan = <DeliveryMan>[
        if (offset > 1) ...?_listOfDeliveryMan,
        ...?page.deliveryMan,
      ];
      _ridersInAll = page.totalSize ?? _listOfDeliveryMan!.length;
      _pageOfRiders = offset;
    } else {
      wasNotRead(apiResponse, 'riders');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> getDeliveryManOrderList(
      BuildContext context, int offset, int? deliveryManId,
      {bool reload = true}) async {
    if (reload) {
      _deliverymanOrderList = null;
      _isLoading = true;
      notifyListeners();
    }
    if (offset == 1) readsAgain('orders');

    ApiResponse apiResponse = await deliveryServiceInterface
        .deliveryManOrderList(offset, deliveryManId);
    if (apiResponse.response?.statusCode == 200) {
      final DeliveryManOrderHistoryModel page =
          DeliveryManOrderHistoryModel.fromJson(apiResponse.response!.data);
      if (offset == 1 || _deliverymanOrderList == null) {
        _deliverymanOrderList = page;
      } else {
        _deliverymanOrderList!.totalSize = page.totalSize;
        _deliverymanOrderList!.offset = page.offset;
        _deliverymanOrderList!.orders!.addAll(page.orders!);
      }
    } else {
      wasNotRead(apiResponse, 'orders');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> getDeliveryManEarningList(
      BuildContext context, int offset, int? deliveryManId,
      {bool reload = true}) async {
    if (reload) {
      _deliveryManEarning = null;
    }
    if (offset == 1) readsAgain('earnings');
    _isLoading = true;
    ApiResponse apiResponse = await deliveryServiceInterface
        .deliveryManEarningList(offset, deliveryManId);
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      if (offset == 1) {
        _deliveryManEarning =
            DeliveryManEarningModel.fromJson(apiResponse.response!.data);
      } else {
        _deliveryManEarning!.totalSize =
            DeliveryManEarningModel.fromJson(apiResponse.response!.data)
                .totalSize;
        _deliveryManEarning!.offset =
            DeliveryManEarningModel.fromJson(apiResponse.response!.data).offset;
        _deliveryManEarning!.orders!.addAll(
            DeliveryManEarningModel.fromJson(apiResponse.response!.data)
                .orders!);
      }
    } else {
      wasNotRead(apiResponse, 'earnings');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> getDeliveryManDetails(int? deliveryManId) async {
    _isLoading = true;
    // The page of another rider never shows the money of the one before.
    if (_deliveryManDetails?.deliveryMan?.id != deliveryManId) {
      _deliveryManDetails = null;
    }
    readsAgain('rider');
    ApiResponse apiResponse =
        await deliveryServiceInterface.deliveryManDetails(deliveryManId);
    if (apiResponse.response?.statusCode == 200) {
      _deliveryManDetails =
          d.DeliveryManDetailsModel.fromJson(apiResponse.response!.data);
    } else {
      wasNotRead(apiResponse, 'rider');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> getTopDeliveryManList(BuildContext context,
      {bool reload = true}) async {
    if (reload) {
      _topDeliveryManList = [];
    }
    readsAgain('best');
    _isLoading = true;
    ApiResponse apiResponse =
        await deliveryServiceInterface.getTopDeliveryManList();
    if (apiResponse.response?.statusCode == 200) {
      _topDeliveryManList =
          TopDeliveryManModel.fromJson(apiResponse.response!.data)
                  .deliveryMan ??
              <DeliveryMan>[];
    } else {
      wasNotRead(apiResponse, 'best');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> getDeliveryManOrderHistoryLogList(
      BuildContext context, int? orderId) async {
    _isLoading = true;
    _changeLogList = null;
    readsAgain('log');
    final ApiResponse answer =
        await deliveryServiceInterface.getDeliverymanOrderHistoryLog(orderId);
    if (answer.response?.statusCode == 200) {
      _changeLogList = <OrderHistoryLogModel>[
        for (final dynamic step in answer.response!.data)
          OrderHistoryLogModel.fromJson(step),
      ];
    } else {
      wasNotRead(answer, 'log');
    }
    _isLoading = false;
    notifyListeners();
  }

  void setDeliveryTypeIndex(int index, bool notify) {
    _selectedDeliveryTypeIndex = index;
    if (notify) {
      notifyListeners();
    }
  }

  Future<void> deliveryManStatusOnOff(
      BuildContext context, int? id, int status) async {
    _isLoading = true;
    ResponseModel responseModel =
        await deliveryServiceInterface.deliveryManStatusOnOff(id, status);
    if (responseModel.isSuccess) {
      getDeliveryManDetails(id);
      _deliveryManDetails!.deliveryMan!.isActive = status;
      _isLoading = false;
      showCustomSnackBarWidget(
          getTranslated('status_updated_successfully', Get.context!),
          Get.context!,
          isToaster: true,
          isError: false);
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> collectCashFromDeliveryMan(
      BuildContext context, int? deliveryManId, String amount,
      {String? currencyCode}) async {
    _isLoading = true;
    notifyListeners();
    ResponseModel responseModel = await deliveryServiceInterface
        .collectCashFromDeliveryMan(deliveryManId, amount,
            currencyCode: currencyCode);
    _isLoading = false;
    if (responseModel.isSuccess) {
      Navigator.pop(Get.context!);
      getDeliveryManDetails(deliveryManId);
      getDeliveryCollectedCashList(Get.context!, deliveryManId, 1);
      showCustomSnackBarWidget(
          getTranslated('amount_collected_from_deliveryman', Get.context!),
          Get.context!,
          isToaster: true,
          isError: false);
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> deleteDeliveryMan(
      BuildContext context, int? deliveryManId) async {
    ResponseModel responseModel =
        await deliveryServiceInterface.deleteDeliveryMan(deliveryManId);
    if (responseModel.isSuccess) {
      deliveryManListURI(1, '');
      showCustomSnackBarWidget(responseModel.message, Get.context!,
          isError: false);
    }
    notifyListeners();
  }

  void setDeliverymanIndex(int? index, bool notify) {
    _deliveryManIndex = index;
    if (notify) {
      notifyListeners();
    }
  }

  final List<String> _identityTypeList = [
    'Passport',
    'Driving Licence',
    'Nid',
    'Company Id'
  ];
  List<String> get identityTypeList => _identityTypeList;

  String? _identityType;
  String? get identityType => _identityType;

  void setIdentityType(String? setValue) {
    if (kDebugMode) {
      print('------$setValue====$_identityType');
    }
    _identityType = setValue;
  }

  String? _countryDialCode = '+880';
  String? get countryDialCode => _countryDialCode;

  void setCountryDialCode(String? setValue) {
    if (kDebugMode) {
      print('------$setValue====$_identityType');
    }
    _countryDialCode = setValue;
  }

  Future<ResponseModel> addNewDeliveryMan(
      BuildContext context, DeliveryManBody deliveryManBody,
      {bool isUpdate = false}) async {
    _isLoading = true;
    notifyListeners();
    ResponseModel responseModel =
        await deliveryServiceInterface.addNewDeliveryMan(
            _profileImage,
            _identityImages,
            deliveryManBody,
            Provider.of<AuthController>(context, listen: false).getUserToken(),
            isUpdate: isUpdate);
    if (responseModel.isSuccess) {
      firstNameController.clear();
      lastNameController.clear();
      phoneController.clear();
      emailController.clear();
      passwordController.clear();
      confirmPasswordController.clear();
      identityNumber.clear();
      addressController.clear();
      _profileImage = null;
      _identityImage = null;
      _identityImages = [];
      isUpdate
          ? showCustomSnackBarWidget(
              getTranslated("delivery_man_updated_successfully", Get.context!),
              Get.context!,
              isError: false)
          : showCustomSnackBarWidget(
              getTranslated("delivery_man_added_successfully", Get.context!),
              Get.context!,
              isError: false);
    }
    _isLoading = false;
    notifyListeners();
    return responseModel;
  }

  Future<void> getDeliveryManWithdrawDetails(
      BuildContext context, int? id) async {
    _isLoading = true;
    _details = null;
    _details = await deliveryServiceInterface.deliveryManWithdrawDetails(id);
    log("===response==>${_details?.toJson()}");
    _isLoading = false;
    notifyListeners();
  }

  int _lastAskedForWithdraws = 0;

  Future<void> getDeliveryManWithdrawList(int offset, String status,
      {bool reload = true}) async {
    if (offset == 1) readsAgain('withdraws');
    if (reload) {
      _withdrawList = [];
      _isLoading = true;
    }
    final int asked = ++_lastAskedForWithdraws;
    ApiResponse apiResponse =
        await deliveryServiceInterface.deliveryManWithdrawList(offset, status);
    // The answer to a question that another one has overtaken.
    if (asked != _lastAskedForWithdraws) return;
    if (apiResponse.response?.statusCode == 200) {
      final DeliveryManWithdrawModel page =
          DeliveryManWithdrawModel.fromJson(apiResponse.response!.data);
      _withdrawList = <Withdraws>[
        if (offset > 1) ..._withdrawList,
        ...?page.withdraws,
      ];
      _withdrawsInAll = page.totalSize ?? _withdrawList.length;
      _pageOfWithdraws = offset;
    } else {
      wasNotRead(apiResponse, 'withdraws');
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Asks only how many wait, for the page that leads to them.
  Future<void> countWithdrawsThatWait() async {
    final ApiResponse answer =
        await deliveryServiceInterface.deliveryManWithdrawList(1, 'pending');
    if (answer.response?.statusCode != 200) return;

    _withdrawsThatWait =
        DeliveryManWithdrawModel.fromJson(answer.response!.data).totalSize;
    notifyListeners();
  }

  Future<void> getDeliveryManReviewList(
      BuildContext context, int offset, int? id,
      {bool reload = true}) async {
    if (offset == 1) {
      _deliveryManReviewList = [];
      _judged = null;
      _isLoading = true;
      readsAgain('reviews');
    }
    ApiResponse apiResponse =
        await deliveryServiceInterface.getDeliveryManReviewList(offset, id);
    if (apiResponse.response?.statusCode == 200) {
      _judged = DeliveryManReviewModel.fromJson(apiResponse.response!.data);
      _deliveryManReviewList.addAll(_judged?.reviews ?? <DeliveryManReview>[]);
    } else {
      wasNotRead(apiResponse, 'reviews');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> deliveryManWithdrawApprovedDenied(BuildContext context, int? id,
      String note, int approved, int? index) async {
    _isLoading = true;
    ResponseModel responseModel = await deliveryServiceInterface
        .deliveryManWithdrawApprovedDenied(id, note, approved);
    if (responseModel.isSuccess) {
      Navigator.pop(Get.context!);
      _withdrawList[index!].approved = approved;
      _readTheChosenWithdraws();
    }
    _isLoading = false;
    notifyListeners();
  }

  int _withdrawTypeIndex = 0;
  int get withdrawTypeIndex => _withdrawTypeIndex;

  static const List<String> _withdrawStates = <String>[
    'all',
    'pending',
    'approved',
    'denied'
  ];

  /// How the server names the part of the list that is shown.
  String get withdrawState => _withdrawStates[_withdrawTypeIndex];

  void setIndex(BuildContext context, int index) {
    _withdrawTypeIndex = index;
    _readTheChosenWithdraws();
    notifyListeners();
  }

  Future<void> _readTheChosenWithdraws() =>
      getDeliveryManWithdrawList(1, withdrawState);

  CollectedCashModel? _collectedCashModel;
  CollectedCashModel? get collectedCashModel => _collectedCashModel;

  Future<void> getDeliveryCollectedCashList(
      BuildContext context, int? deliveryManId, int offset) async {
    if (offset == 1) readsAgain('cash');
    ApiResponse apiResponse = await deliveryServiceInterface
        .getDeliveryManCollectedCashList(deliveryManId, offset);
    if (apiResponse.response != null &&
        apiResponse.response!.statusCode == 200) {
      if (offset == 1) {
        _collectedCashModel = null;
        _collectedCashModel =
            CollectedCashModel.fromJson(apiResponse.response!.data);
      } else {
        _collectedCashModel!.totalSize =
            CollectedCashModel.fromJson(apiResponse.response!.data).totalSize;
        _collectedCashModel!.offset =
            CollectedCashModel.fromJson(apiResponse.response!.data).offset;
        _collectedCashModel!.collectedCash!.addAll(
            CollectedCashModel.fromJson(apiResponse.response!.data)
                .collectedCash!);
      }
    } else {
      wasNotRead(apiResponse, 'cash');
    }
    _isLoading = false;
    notifyListeners();
  }
}
