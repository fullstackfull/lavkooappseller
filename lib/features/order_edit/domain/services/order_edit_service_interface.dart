import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';

abstract class OrderEditServiceInterface {



  Future<dynamic> getSellerProductList({
    required String sellerId,
    required int offset,
    required String languageCode,
    required String search,
    required String orderId,
  });


  Future<dynamic> editOrderSubmit({
    required Map<String, dynamic> data,
  });

  Future<ApiResponse> switchToCod(int orderId);

  /// Gives the customer back what an edit made the order cheaper by; [way] is `wallet` or `manually`.
  Future<ApiResponse> returnAmountToCustomer(
      {required int orderId,
      required double amount,
      required String way,
      required String note});

  /// Records that the shop has the cash an edit added to the order.
  Future<ApiResponse> markDueAmountAsPaid(int orderId);

  Future<dynamic> editOrderValidation({
    required Map<String, dynamic> data,
  });

}