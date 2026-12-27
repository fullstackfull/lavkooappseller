import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/vat_management/controllers/vat_controller.dart';
import 'package:syriacosmeticsmanger/features/vat_management/domain/models/vat_report_model.dart';
import 'package:syriacosmeticsmanger/features/vat_management/domain/services/vat_service_interface.dart';
import 'package:syriacosmeticsmanger/features/vat_management/screens/vat_report_screen.dart';

import 'support/a_page_with_words.dart';

const String _refusal = 'حسابك لا يعمل في ذلك السوق';

class _Report implements VatServiceInterface {
  bool isRefused = false;
  int orders = 12;
  final List<int?> pages = <int?>[];

  @override
  Future<ApiResponse> getVatReport(
      int? limit, int? offset, String? startDate, String? endDate) async {
    pages.add(offset);
    if (isRefused) return ApiResponse.withError(_refusal);

    return ApiResponse.withSuccess(Response<dynamic>(
        requestOptions: RequestOptions(),
        statusCode: 200,
        data: <String, dynamic>{
          'total_tax': 3,
          'total_orders': 12,
          'total_order_amount': 30,
          'total_size': 12,
          'limit': '10',
          'offset': '$offset',
          'type_wise_taxes_list': <Object>[],
          'order_transactions': <Object>[
            for (int order = offset! * 10 - 9;
                order <= orders && order <= offset * 10;
                order++)
              <String, dynamic>{
                'order_id': order,
                'order_amount': 2.5,
                'tax': 0.25
              },
          ],
        }));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  test('the page asked for is the one read, and stands under the ones before',
      () async {
    final _Report report = _Report();
    final VatController controller = VatController(vatServiceInterface: report);

    await controller.getVatReportList(1);
    await controller.getVatReportList(2);

    expect(report.pages, <int>[1, 2]);
    expect(
        controller.vatReportModel!.orderTransactions!
            .map((OrderTransactions one) => one.orderId),
        <int>[for (int order = 1; order <= 12; order++) order]);

    await controller.getVatReportList(1);
    expect(controller.vatReportModel!.orderTransactions, hasLength(10));
  });

  testWidgets('a report that was refused says why, and is asked for again',
      (WidgetTester tester) async {
    final _Report report = _Report()
      ..isRefused = true
      ..orders = 0;
    await openWithWords(tester, const VatReportScreen(),
        providers: <ChangeNotifierProvider<dynamic>>[
          ChangeNotifierProvider<VatController>(
              create: (_) => VatController(vatServiceInterface: report)),
        ]);
    await tester.pump(const Duration(seconds: 1));
    expect(
        find.widgetWithText(OutlinedButton, 'إعادة المحاولة'), findsOneWidget);

    report.isRefused = false;
    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('إعادة المحاولة'), findsNothing);
    expect(find.text('لا يوجد تقرير ضريبي'), findsOneWidget);
  });
}
