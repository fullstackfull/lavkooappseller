import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/customer_model.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pos_customer_id.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/services/cart_service_interface.dart';
import 'package:syriacosmeticsmanger/helper/tells_what_was_not_read.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';


/// Whom the sale in hand is for, and the customers it can be for.
class CustomerController extends ChangeNotifier with TellsWhatWasNotRead {
  final CartServiceInterface cartServiceInterface;
  CustomerController({required this.cartServiceInterface});

  /// Those who were found last. They stay while others are looked for.
  List<Customers>? _searchedCustomerList;
  List<Customers>? get searchedCustomerList =>_searchedCustomerList;

  bool _isLooking = false;
  bool get isLooking => _isLooking;
  int _lastQuestion = 0;

  int? _customerId = 0;
  int? get customerId => _customerId;

  String? _customerSelectedName = '';
  String? get customerSelectedName => _customerSelectedName;

  String? _customerSelectedMobile = '';
  String? get customerSelectedMobile => _customerSelectedMobile;


  Future<void> getCustomerList(String type) {
    _searchedCustomerList = null;

    return _read(() async => await cartServiceInterface.getCustomerList(type));
  }

  Future<void> searchCustomer(BuildContext context,String searchName) => _read(() async => await cartServiceInterface.customerSearch(searchName));

  /// The answer to an earlier question may come after the one that was asked last, and is not wanted then.
  Future<void> _read(Future<ApiResponse> Function() ask) async {
    final int question = ++_lastQuestion;
    _isLooking = true;
    readsAgain();
    // Asked for by a page that is just being built, at times.
    Future<void>.microtask(notifyListeners);

    final ApiResponse response = await ask();
    if(question != _lastQuestion) return;

    _isLooking = false;
    if(response.response?.statusCode == 200) {
      _searchedCustomerList = CustomerModel.fromJson(response.response!.data).customers ?? <Customers>[];
    }else {
      wasNotRead(response);
    }
    notifyListeners();
  }

  void setCustomerInfo(int? id, String? name, String? phone,  bool notify, double? customerBalance) {
    _customerId = id;
    _customerSelectedName = name;
    _customerSelectedMobile  = phone;

    Provider.of<CartController>(Get.context!, listen: false).setCurrentCartCustomerInfo(id, name, phone, customerBalance, notify);
    if(notify) {
      notifyListeners();
    }
  }

  /// The next customer at the counter has no name yet.
  void serveAWalkIn() {
    Provider.of<CartController>(Get.context!, listen: false).searchCustomerController.text = PosCustomerId.walkInName;
    setCustomerInfo(0, PosCustomerId.walkInName, '', true, 0);
  }
}
