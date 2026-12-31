import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/interface/repository_interface.dart';

abstract class OrderEditRepositoryInterface implements RepositoryInterface {
  Future<ApiResponse> getSellerProductList({
    required String sellerId,
    required int offset,
    required String languageCode,
    required String search,
    required String orderId,
  });


  Future<ApiResponse> editOrderSubmit(Map<String, dynamic> data);

  Future<ApiResponse> switchToCod(int orderId);

  /// Gives the customer back what an edit made the order cheaper by; [way] is `wallet` or `manually`.
  Future<ApiResponse> returnAmountToCustomer(
      {required int orderId,
      required double amount,
      required String way,
      required String note});

  /// Records that the shop has the cash an edit added to the order.
  Future<ApiResponse> markDueAmountAsPaid(int orderId);

  Future<ApiResponse> editOrderValidation(Map<String, dynamic> data);


}
