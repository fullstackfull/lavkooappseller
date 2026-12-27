import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/services/delivery_service_interface.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/top_delivery_man_view_widget.dart';

import 'support/a_page_with_words.dart';

class _Riders implements DeliveryServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  testWidgets(
      'the best riders are drawn before anyone was read, and when reading them failed',
      (WidgetTester tester) async {
    await openWithWords(
        tester,
        const Scaffold(
            body: SingleChildScrollView(
                child: TopDeliveryManViewWidget(isMain: true))),
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<DeliveryManController>(
              create: (_) =>
                  DeliveryManController(deliveryServiceInterface: _Riders())),
        ]);

    expect(tester.takeException(), isNull);
    expect(find.text('أفضل مندوبي التوصيل'), findsOneWidget);
  });
}
