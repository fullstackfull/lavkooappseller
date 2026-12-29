import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/shipping/domain/models/category_wise_shipping_model.dart';
import 'package:syriacosmeticsmanger/features/shipping/domain/models/shipping_model.dart';
import 'package:syriacosmeticsmanger/features/shipping/domain/services/shipping_service_interface.dart';
import 'package:syriacosmeticsmanger/features/shipping/domain/way_of_charging.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';
import 'package:syriacosmeticsmanger/helper/tells_what_was_not_read.dart';

/// How the shop charges for delivery and what it asks. Whatever is sent answers nothing when the server took
/// it, and otherwise why it did not.
class ShippingController extends ChangeNotifier with TellsWhatWasNotRead {
  ShippingController({required this.shippingServiceInterface});

  final ShippingServiceInterface shippingServiceInterface;

  /// The parts of the pages that may stay unread.
  static const String ways = 'ways';
  static const String departments = 'departments';

  List<ShippingModel>? _shippingList;
  List<ShippingModel>? get shippingList => _shippingList;

  List<AllCategoryShippingCost>? _categoryWiseShipping;
  List<AllCategoryShippingCost>? get categoryWiseShipping =>
      _categoryWiseShipping;

  String? _selectedShippingType;
  String? get selectedShippingType => _selectedShippingType;

  /// The way the customers of the shop pay by, as far as the server has said it.
  WayOfCharging? get wayInUse => WayOfCharging.of(_selectedShippingType);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> getShippingList(String token) async {
    readsAgain(ways);
    final ApiResponse answer =
        await shippingServiceInterface.getShippingMethod(token);
    if (answer.response?.statusCode == 200) {
      _shippingList = <ShippingModel>[
        for (final dynamic way in answer.response!.data as List<dynamic>)
          ShippingModel.fromJson(way as Map<String, dynamic>),
      ];
    } else {
      wasNotRead(answer, ways);
    }
    notifyListeners();
  }

  Future<String?> addShippingMethod(ShippingModel way) =>
      _change(() => shippingServiceInterface.addShipping(way));

  /// The server puts a way back on offer whenever it is changed: one the shop had taken off is taken off again.
  Future<String?> updateShippingMethod(ShippingModel way) =>
      _change(() async {
        final ApiResponse answer = await shippingServiceInterface
            .updateShipping(way.title, way.duration, way.cost, way.id);
        final bool wasTaken = ApiChecker.refusalIn(answer) == null;

        return wasTaken && way.status == 0
            ? await shippingServiceInterface.shippingOnOff(way.id, 0)
                as ApiResponse
            : answer;
      });

  Future<String?> deleteShipping(int id) =>
      _change(() => shippingServiceInterface.deleteShipping(id));

  Future<String?> shippingOnOff(ShippingModel way, {required bool isOffered}) =>
      _change(() => shippingServiceInterface.shippingOnOff(
          way.id, isOffered ? 1 : 0));

  /// Changes something about the ways an order can be sent by, and reads them again.
  Future<String?> _change(Future<dynamic> Function() send) =>
      _send(send, thenRead: _readWaysAgain);

  Future<void> _readWaysAgain() => getShippingList(
      Provider.of<AuthController>(Get.context!, listen: false).getUserToken());

  Future<void> getCategoryWiseShippingMethod() async {
    readsAgain(departments);
    final ApiResponse answer =
        await shippingServiceInterface.getCategoryWiseShippingMethod();
    if (answer.response?.statusCode == 200) {
      _categoryWiseShipping =
          CategoryWiseShippingModel.fromJson(answer.response!.data)
                  .allCategoryShippingCost ??
              <AllCategoryShippingCost>[];
    } else {
      wasNotRead(answer, departments);
    }
    notifyListeners();
  }

  /// What delivery costs in each of the departments [ids], and whether each piece is charged for.
  Future<String?> setCategoryWiseShippingCost(
          {required List<int?> ids,
          required List<double> costs,
          required List<bool> isPerPiece}) =>
      _send(
          () => shippingServiceInterface.setCategoryWiseShippingCost(ids, costs,
              <int>[for (final bool each in isPerPiece) each ? 1 : 0]),
          thenRead: getCategoryWiseShippingMethod);

  Future<void> getSelectedShippingMethodType(BuildContext context) async {
    final ApiResponse answer =
        await shippingServiceInterface.getSelectedShippingMethodType();
    if (answer.response?.statusCode == 200) {
      _chargesBy(answer.response!.data['type'] as String?);
    } else {
      ApiChecker.checkApi(answer);
    }
    notifyListeners();
  }

  Future<String?> setShippingMethodType(WayOfCharging way) => _send(
      () => shippingServiceInterface.setShippingMethodType(way.wire),
      thenRead: () async => _chargesBy(way.wire));

  void _chargesBy(String? way) {
    _selectedShippingType = way;
    Provider.of<SplashController>(Get.context!, listen: false)
        .initShippingType(way);
  }

  Future<String?> _send(Future<dynamic> Function() send,
      {required Future<void> Function() thenRead}) async {
    _isLoading = true;
    notifyListeners();
    final String? refusal =
        ApiChecker.refusalIn(await send() as ApiResponse);
    if (refusal == null) await thenRead();
    _isLoading = false;
    notifyListeners();

    return refusal;
  }
}
