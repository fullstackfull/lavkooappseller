import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/refund/controllers/refund_controller.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_details_model.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/services/refund_service_interface.dart';

import 'support/a_page_with_words.dart';

class _Refunds implements RefundServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<ApiResponse>.value(answered(<String, Object>{}));
}

void main() {
  test('a piece costs what the order charged for it, however many were taken',
      () {
    final RefundDetailsModel bought = RefundDetailsModel(
        productPrice: 28, quntity: 2, productTotalDiscount: 5.5);

    expect(bought.priceOfAPiece, 25.25);
    expect(bought.discountOfAPiece, 2.75);
  });

  testWidgets(
      'the list opens on the approved after an approval and on the rejected after a refusal',
      (WidgetTester tester) async {
    final RefundController refunds =
        RefundController(refundServiceInterface: _Refunds());
    await openWithWords(tester, const Scaffold());

    // The tabs of RefundScreen: all, pending, approved, rejected, refunded.
    await refunds.updateRefundStatus(
        navigatorKey.currentContext!, 1, 'approved', '');
    expect(refunds.refundTypeIndex, 2);

    await refunds.updateRefundStatus(
        navigatorKey.currentContext!, 1, 'rejected', 'opened');
    expect(refunds.refundTypeIndex, 3);
    await tester.pump(const Duration(seconds: 6));
  });
}
