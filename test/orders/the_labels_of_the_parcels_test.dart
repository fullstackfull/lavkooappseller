import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/parcel_labels_button_widget.dart';
import 'package:syriacosmeticsmanger/features/reports/controllers/report_controller.dart';
import 'package:syriacosmeticsmanger/features/reports/domain/services/report_service_interface.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

import '../support/a_page_with_words.dart';

class _Asked implements ReportServiceInterface {
  final List<(String, Map<String, dynamic>)> exports =
      <(String, Map<String, dynamic>)>[];

  @override
  Future<dynamic> downloadExport(
      String uri, Map<String, dynamic> queryParameters) async {
    exports.add((uri, queryParameters));
    return ApiResponse.withError('No label');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Order _order(int id, String status, {String type = 'default_type'}) =>
    Order.fromJson(<String, dynamic>{
      'id': id,
      'order_status': status,
      'order_type': type,
    });

void main() {
  testWidgets('labels are asked for the orders that still have to be carried',
      (WidgetTester tester) async {
    final _Asked server = _Asked();
    await openWithWords(
      tester,
      ChangeNotifierProvider<ReportController>(
        create: (_) => ReportController(reportServiceInterface: server),
        child: Scaffold(
          body: ParcelLabelsButtonWidget(orders: <Order>[
            _order(1, 'confirmed'),
            _order(2, 'processing'),
            _order(3, 'delivered'),
            _order(4, 'confirmed', type: 'POS'),
          ]),
        ),
      ),
    );

    await tester.tap(find.text('اطبع الملصقات'));
    await tester.pump();

    expect(server.exports.single.$1, AppConstants.parcelLabels);
    expect(server.exports.single.$2, <String, dynamic>{
      'order_ids[]': <int>[1, 2],
    });
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('an order that has left offers no label',
      (WidgetTester tester) async {
    await openWithWords(
      tester,
      ChangeNotifierProvider<ReportController>(
        create: (_) => ReportController(reportServiceInterface: _Asked()),
        child: Scaffold(
            body: ParcelLabelsButtonWidget(
                orders: <Order>[_order(3, 'out_for_delivery')])),
      ),
    );

    expect(find.byIcon(Icons.print_outlined), findsNothing);
  });
}
