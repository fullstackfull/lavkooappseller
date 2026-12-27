import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/services/delivery_service_interface.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';

class _NoRiders implements DeliveryServiceInterface {
  @override
  Future<dynamic> getDeliveryManList() async =>
      ApiResponse.withSuccess(Response<List<dynamic>>(
          requestOptions: RequestOptions(path: '/riders'),
          statusCode: 200,
          data: <dynamic>[]));

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// The setup of such an order could not be saved at all: its rider had no place in the list, and the place was read.
void main() {
  test('the list of riders stands at none chosen', () async {
    final DeliveryManController riders =
        DeliveryManController(deliveryServiceInterface: _NoRiders());

    await riders.getDeliveryManList(Order(deliveryManId: 7));

    expect(riders.deliveryManIndex, 0);
    expect(riders.deliveryManIds[riders.deliveryManIndex!], 0);
  });
}
