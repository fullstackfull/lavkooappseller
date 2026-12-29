import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/security_controller.dart';
import 'package:syriacosmeticsmanger/features/security/domain/services/security_service_interface.dart';
import 'package:syriacosmeticsmanger/features/security/screens/security_screen.dart';

import 'support/a_page_with_words.dart';

/// A shop with one person in it and a record of two acts, whose server refuses everybody it is asked to add.
class _Desk implements SecurityServiceInterface {
  final List<Map<String, dynamic>> asked = <Map<String, dynamic>>[];

  @override
  Future<dynamic> getStaff() async =>
      answered(<String, dynamic>{'staff': <Object>[]});
  @override
  Future<dynamic> getAccess() async => answered(<String, dynamic>{
        'holders': <Object>[
          <String, Object>{'type': 'owner', 'id': 1, 'name': 'نورة'}
        ]
      });
  @override
  Future<dynamic> getRoles() async =>
      answered(<String, dynamic>{'roles': <Object>[]});
  @override
  Future<dynamic> getKeys() async =>
      answered(<String, dynamic>{'keys': <Object>[]});
  @override
  Future<dynamic> getWebhooks() async =>
      answered(<String, dynamic>{'webhooks': <Object>[]});
  @override
  Future<dynamic> getAudit({String? action}) async =>
      answered(<String, dynamic>{
        'entries': <Object>[
          <String, Object>{
            'id': 2,
            'action': 'seller.role_created',
            'created_at': '2026-12-01T09:00:00Z'
          },
          <String, Object>{
            'id': 1,
            'action': 'warehouse.never_named_before',
            'created_at': '2026-12-01T08:00:00Z'
          },
        ]
      });
  @override
  Future<dynamic> getPermissions() async =>
      answered(<String, dynamic>{'groups': <String, dynamic>{}});
  @override
  Future<dynamic> getEvents() async =>
      answered(<String, dynamic>{'events': <Object>[]});
  @override
  Future<dynamic> getDeliveries({int? webhookId}) async =>
      answered(<String, dynamic>{'deliveries': <Object>[]});

  @override
  Future<dynamic> saveStaff(Map<String, dynamic> payload, {int? id}) async {
    asked.add(payload);
    return ApiResponse.withError('كلمة المرور قصيرة');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<_Desk> _open(WidgetTester tester, {String part = 'people'}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(400, 1500);
  addTearDown(tester.view.reset);
  final _Desk desk = _Desk();
  await openWithWords(tester, SecurityScreen(part: part),
      providers: <SingleChildWidget>[
        ChangeNotifierProvider<SecurityController>(
            create: (_) => SecurityController(securityServiceInterface: desk)),
      ]);
  await tester.pumpAndSettle();

  return desk;
}

void main() {
  testWidgets(
      'a person is sent only once every field is there, and a refusal leaves them as they were typed',
      (WidgetTester tester) async {
    final _Desk desk = await _open(tester);
    await tester.tap(find.text('إضافة شخص'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(desk.asked, isEmpty);
    expect(find.text('اكتب الاسم'), findsOneWidget);
    expect(find.text('اكتب بريدًا إلكترونيًا كاملًا'), findsOneWidget);
    expect(find.text('اكتب كلمة المرور'), findsOneWidget);

    for (final (int at, String typed)
        in <String>['سارة', 'sara@example.com', 'short'].indexed) {
      await tester.enterText(find.byType(TextField).at(at), typed);
    }
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(desk.asked.single, containsPair('email', 'sara@example.com'));
    expect(find.text('كلمة المرور قصيرة'), findsOneWidget);
    expect(find.text('sara@example.com'), findsOneWidget);
  });

  testWidgets('an act nobody has named yet is told by what it is about',
      (WidgetTester tester) async {
    await _open(tester, part: 'log');

    expect(find.text('أُضيف دور'), findsOneWidget);
    expect(find.textContaining('never_named_before'), findsNothing);
    expect(find.text('تغيير في المتجر'), findsOneWidget);
  });
}
