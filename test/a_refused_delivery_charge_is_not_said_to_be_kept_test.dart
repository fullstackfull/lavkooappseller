import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/domain/services/auth_service_interface.dart';
import 'package:syriacosmeticsmanger/features/settings/screens/order_wise_shipping_add_screen.dart';
import 'package:syriacosmeticsmanger/features/shipping/controllers/shipping_controller.dart';
import 'package:syriacosmeticsmanger/features/shipping/domain/models/shipping_model.dart';
import 'package:syriacosmeticsmanger/features/shipping/domain/services/shipping_service_interface.dart';

import 'support/a_page_of_the_shop.dart';
import 'support/a_page_with_words.dart';

class _NoAuthService extends Fake implements AuthServiceInterface {}

class _SignedIn extends AuthController {
  _SignedIn() : super(authServiceInterface: _NoAuthService());

  @override
  String getUserToken() => 'dummy-session-token-for-the-tests';
}

/// The server as it answers a form it does not take: with 200 and a list of complaints.
class _ComplainingService extends Fake implements ShippingServiceInterface {
  final List<ShippingModel?> sent = <ShippingModel?>[];

  @override
  Future<ApiResponse> addShipping(ShippingModel? shipping) async {
    sent.add(shipping);

    return answered(<String, Object>{
      'errors': <Map<String, String>>[
        <String, String>{'code': 'cost', 'message': 'لا يُقبل هذا الأجر'},
      ],
    });
  }
}

void main() {
  testWidgets(
      'a way of delivery the server did not take is told in its sheet, which stays open',
      (WidgetTester tester) async {
    final _ComplainingService server = _ComplainingService();
    final ShippingController shipping =
        ShippingController(shippingServiceInterface: server);

    await openInTheShop(
      tester,
      (BuildContext context) => TextButton(
        onPressed: () => OrderWiseShippingAddScreen.show(context),
        child: const Text('open'),
      ),
      locale: const Locale('ar', 'SA'),
      providers: <SingleChildWidget>[
        ChangeNotifierProvider<AuthController>(create: (_) => _SignedIn()),
        ChangeNotifierProvider<ShippingController>.value(value: shipping),
      ],
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    for (final (int at, String words)
        in <String>['في اليوم نفسه', 'قبل العاشرة مساءً', '45'].indexed) {
      await tester.enterText(find.byType(TextField).at(at), words);
    }
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('حفظ'));
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(server.sent, hasLength(1));
    expect(find.text('لا يُقبل هذا الأجر'), findsOneWidget);
    expect(find.byType(OrderWiseShippingAddScreen), findsOneWidget);
    expect(find.text('45'), findsWidgets);
  });
}
