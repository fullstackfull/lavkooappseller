import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/order_edit/domain/repositories/order_edit_repository_interface.dart';
import 'package:syriacosmeticsmanger/features/order_edit/domain/services/order_edit_service_interface.dart';

class OrderEditService implements OrderEditServiceInterface {
  final OrderEditRepositoryInterface orderEditRepositoryInterface;

  OrderEditService({required this.orderEditRepositoryInterface});

  @override
  Future getSellerProductList({
    required String sellerId,
    required int offset,
    required String languageCode,
    required String search,
    required String orderId
  }) {
    return orderEditRepositoryInterface.getSellerProductList(
      sellerId: sellerId,
      offset: offset,
      languageCode: languageCode,
      search: search,
      orderId: orderId
    );
  }

  @override
  Future editOrderSubmit({required Map<String, dynamic> data}) {
    return orderEditRepositoryInterface.editOrderSubmit(data);
  }


  @override
  Future<ApiResponse> switchToCod(int orderId) {
    return orderEditRepositoryInterface.switchToCod(orderId);
  }

  @override
  Future editOrderValidation({required Map<String, dynamic> data}) {
    return orderEditRepositoryInterface.editOrderValidation(data);
  }

  @override
  Future<ApiResponse> returnAmountToCustomer(
          {required int orderId,
          required double amount,
          required String way,
          required String note}) =>
      orderEditRepositoryInterface.returnAmountToCustomer(
          orderId: orderId, amount: amount, way: way, note: note);

  @override
  Future<ApiResponse> markDueAmountAsPaid(int orderId) =>
      orderEditRepositoryInterface.markDueAmountAsPaid(orderId);
}
