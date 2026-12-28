import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/pick_lavkoo_days.dart';
import 'package:syriacosmeticsmanger/helper/tells_what_was_not_read.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order/domain/services/order_service_interface.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_list_filter_model.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';
import 'package:syriacosmeticsmanger/helper/validation_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';

class OrderController extends ChangeNotifier with TellsWhatWasNotRead {
  final OrderServiceInterface orderServiceInterface;
  OrderController({required this.orderServiceInterface});

  String? _paymentStatus;
  String? get paymentStatus =>_paymentStatus;
  String? _orderStatus;
  String? get orderStatus =>_orderStatus;
  OrderModel? _orderModel;
  OrderModel? get orderModel => _orderModel;

  final bool _selfDelivery = false;
  final bool _thirdPartyDelivery = false;
  bool get selfDelivery => _selfDelivery;
  bool get thirdPartyDelivery => _thirdPartyDelivery;

  FilePickerResult? _otherFile;
  FilePickerResult? get otherFile => _otherFile;

  PlatformFile? fileNamed;
  File? file;
  int?  fileSize;
  bool assigning = false;
  final int _offset = 1;
  int get offset => _offset;
  DateTime? _startDate;
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  DateTime? get startDate => _startDate;
  DateFormat get dateFormat => _dateFormat;

  bool _isLoading = false;
  bool get isLoading => _isLoading;
  int _orderTypeIndex = 0;
  int get orderTypeIndex => _orderTypeIndex;


  String _orderType = 'all';
  String get orderType => _orderType;

  String? _addOrderStatusErrorText;
  String? get addOrderStatusErrorText => _addOrderStatusErrorText;

  List<String>? _paymentImageList;
  List<String>? get paymentImageList => _paymentImageList;


  bool _isAddressLoading = false;
  bool get isAddressLoading => _isAddressLoading;

  bool _isFilterActive = false;
  bool get isFilterActive => _isFilterActive;


  OrderListFilterModel filterModel = OrderListFilterModel();

  /// Rises each time an order was moved on, for whoever counts the orders that wait.
  final ValueNotifier<int> movedOn = ValueNotifier<int>(0);

  Future<void> getOrderList(BuildContext? context, int offset, String status, OrderListFilterModel? filter, {bool reload = true}) async {
    readsAgain();
    if(reload) {
      _orderModel = null;
    }
    if(offset == 1 && _typeOfTheTab.contains(status)) {
      // Other pages ask for the same list, so the tab that is lit is always the one whose orders are shown.
      _orderType = status;
      _orderTypeIndex = _typeOfTheTab.indexOf(status);
    }
    _isLoading = true;
    _isFilterActive = false;
    ApiResponse apiResponse = await orderServiceInterface.getOrderList(offset, status, filter);
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      final OrderModel page = OrderModel.fromJson(apiResponse.response!.data);
      if(offset == 1 ) {
        _orderModel = page;
      } else {
        _orderModel!.totalSize = page.totalSize;
        _orderModel!.offset = page.offset;
        _orderModel!.orders!.addAll(page.orders ?? []);
      }

      _paymentStatus = _orderModel!.orders!.isNotEmpty ? _orderModel!.orders!.last.paymentStatus : null;

      if(filter != null && ValidationHelper.canOrderFilter(filter)) {
        _isFilterActive = true;
      }
    } else {
      wasNotRead(apiResponse);
    }
    notifyListeners();
  }



  /// Forgets the list of the shop that was signed in, so that the next one to sign in on this phone is asked for its own.
  void forgetOrders() {
    _orderModel = null;
    _orderTypeIndex = 0;
    _orderType = 'all';
    _isFilterActive = false;
    filterModel = OrderListFilterModel();
    _startDateFilter = null;
    _endDateFilter = null;
    notifyListeners();
  }

  /// What each tab of the list asks for, by the number of the tab.
  static const List<String> _typeOfTheTab = <String>[
    'all', 'pending', 'processing', 'delivered', 'returned', 'failed', 'canceled', 'confirmed', 'out_for_delivery',
  ];

  void setIndex(BuildContext context, int index, {bool notify = true}) {
    resetFilters(refreshOrderList: false, notify: false);
    getOrderList(context, 1, _typeOfTheTab[index], null);
    if(notify) {
      notifyListeners();
    }
  }


  Future <void> selectDate(BuildContext context, {DateTime? dateTime})async {
    await pickLavkooDay(
      context,
      day: dateTime ?? DateTime.now(),
      first: DateTime(2022),
      last: DateTime(2030),
    ).then((date) {
      if (date == null) return;
      _startDate = date;
      notifyListeners();
    });
  }


  Future<ApiResponse> editShippingAndBillingAddress({String? orderID, String? addressType, String? contactPersonName, String? phone,
    String? city, String? zip, String? address, String? email, String? latitude, String? longitude,}) async {
    assigning = true;
    _isAddressLoading = true;
    notifyListeners();
    ApiResponse apiResponse = await orderServiceInterface.orderAddressEdit(orderID: orderID,addressType: addressType, contactPersonName: contactPersonName,
    phone: phone, city: city, zip: zip, address: address, email: email, latitude: latitude, longitude: longitude);
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      Navigator.of(Get.context!).pop();
      showCustomSnackBarWidget(getTranslated('address_updated_successfully', Get.context!), Get.context!, isToaster: true, isError: false);
      Provider.of<OrderDetailsController>(Get.context!, listen: false)
        ..getOrderDetails(orderID.toString())
        ..getOrderBreakdown(orderID.toString());
    } else {
      assigning = false;
      ApiChecker.checkApi(apiResponse);
    }
    _isAddressLoading = false;
    notifyListeners();
    return apiResponse;
  }


  DateTime? _startDateFilter;
  DateTime? _endDateFilter;

  DateTime? get startDateFilter => _startDateFilter;
  DateTime? get endDateFilter => _endDateFilter;
  DateFormat get dateFormatFilter => _dateFormat;

  void selectFilterDate(String type, BuildContext context){
    pickLavkooDay(
      context,
      day: DateTime.now(),
      first: DateTime(2022),
      last: DateTime(2030),
    ).then((date) {
      if (date == null) return;
      if (type == 'start') {
        _startDateFilter = date;
        filterModel.startDate = date.toString();
      } else {
        _endDateFilter = date;
        filterModel.endDate = date.toString();
      }
      notifyListeners();
    });
  }

  String? _customerOfTheFilter;

  /// Whose orders the filter asks for. It is not the customer the till sells to.
  String? get customerOfTheFilter => _customerOfTheFilter;

  void askForOrdersOf(int customerId, String name) {
    filterModel.selectedCustomerId = customerId == -1 ? 'all' : '$customerId';
    _customerOfTheFilter = name;
    notifyListeners();
  }

  void resetCustomerId() => filterModel.selectedCustomerId = null;

  void emptyCustomerTextField() => _customerOfTheFilter = null;

  void resetFilters({bool notify = true, bool refreshOrderList = true}) {
    filterModel = OrderListFilterModel();
    _startDateFilter = null;
    _endDateFilter = null;
    this
      ..resetCustomerId()
      ..emptyCustomerTextField();
    if(refreshOrderList) {
      getOrderList(Get.context!, 1, _orderType, null);
    }
    if(notify) {
      notifyListeners();
    }
  }

}
