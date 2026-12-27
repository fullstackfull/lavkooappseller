import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/response_model.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/offline_sales_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pending_pos_order.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/unsent_sale_authority.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/services/cart_service_interface.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/unsent_sale_server.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/failed_sales_sheet.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/services/profice_service_interface.dart';

class _Service implements CartServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Profile extends ProfileController {
  _Profile() : super(profileServiceInterface: _ProfileService());

  @override
  int? get userId => 3;
}

class _ProfileService implements ProfileServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<ResponseModel>.value(ResponseModel(true, ''));
}

class _Server implements UnsentSaleServer {
  int asked = 0;
  bool isReached = true;

  @override
  Future<UnsentSaleAuthority?> authority() async {
    asked++;
    if (!isReached) {
      return null;
    }

    return UnsentSaleAuthority.fromPrincipal(<String, Object?>{
      'principal_type': 'owner',
      'unsent_sales_can_be_written_off': true
    });
  }

  @override
  Future<WriteOffAnswer> writeOff(PendingPosOrder sale,
          {required String reason, required String amountAsShown}) async =>
      WriteOffAnswer.writtenOff;
}

void main() {
  testWidgets(
      'a till opened after the profile arrived still asks who may write a sale off',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final _Server server = _Server();
    final OfflineSalesController outbox = OfflineSalesController(
        cartServiceInterface: _Service(),
        sharedPreferences: await SharedPreferences.getInstance(),
        server: server,
        hasSession: () => true);
    await tester.pumpWidget(ChangeNotifierProvider<ProfileController>(
        create: (_) => _Profile(),
        child: MaterialApp(
            navigatorKey: navigatorKey, home: const SizedBox.shrink())));

    await outbox.enqueue(
        orderBody: <String, dynamic>{'cart': <Object>[]},
        orderAmount: 60,
        customerName: 'Layla',
        idempotencyKey: 'key-1');
    await tester.pump();
    await tester.pump();

    expect(server.asked, 1);
    expect(outbox.authority.serverTakesWriteOffs, isTrue);
    expect(outbox.pending.single.takenBy, UnsentSaleAuthority.owner);
    await tester.pump();
    expect(server.asked, 1, reason: 'once for a session');
  });

  testWidgets(
      'opening the unsent sales asks again after the first question met no network',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final _Server server = _Server()..isReached = false;
    final OfflineSalesController outbox = OfflineSalesController(
        cartServiceInterface: _Service(),
        sharedPreferences: await SharedPreferences.getInstance(),
        server: server,
        hasSession: () => true,
        signedInSellerId: () => '3',
        sessionsEnded: () => 0);
    await outbox.readAuthority();
    expect(outbox.authority.isOwner, isFalse);

    server.isReached = true;
    await tester
        .pumpWidget(ChangeNotifierProvider<OfflineSalesController>.value(
      value: outbox,
      child: MaterialApp(
          home: Builder(
              builder: (BuildContext context) => TextButton(
                  onPressed: () => FailedSalesSheet.show(context),
                  child: const Text('open')))),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(outbox.authority.isOwner, isTrue);
  });
}
