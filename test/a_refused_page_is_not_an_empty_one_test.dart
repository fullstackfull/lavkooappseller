import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/security_controller.dart';
import 'package:syriacosmeticsmanger/features/security/domain/services/security_service_interface.dart';
import 'package:syriacosmeticsmanger/features/security/screens/security_screen.dart';

import 'support/a_page_with_words.dart';

const String _refusal = 'هذا الإجراء يشمل كل أسواق المتجر، وحسابك لا يشملها';

class _Desk implements SecurityServiceInterface {
  bool isRefused = true;

  Future<dynamic> _answer(Map<String, dynamic> data) async =>
      isRefused ? ApiResponse.withError(_refusal) : answered(data);

  @override
  Future<dynamic> getStaff() => _answer(<String, dynamic>{'staff': <Object>[]});
  @override
  Future<dynamic> getAccess() =>
      _answer(<String, dynamic>{'holders': <Object>[]});
  @override
  Future<dynamic> getRoles() => _answer(<String, dynamic>{'roles': <Object>[]});
  @override
  Future<dynamic> getKeys() => _answer(<String, dynamic>{'keys': <Object>[]});
  @override
  Future<dynamic> getWebhooks() =>
      _answer(<String, dynamic>{'webhooks': <Object>[]});
  @override
  Future<dynamic> getAudit({String? action}) =>
      _answer(<String, dynamic>{'entries': <Object>[]});
  @override
  Future<dynamic> getPermissions() =>
      _answer(<String, dynamic>{'groups': <String, dynamic>{}});
  @override
  Future<dynamic> getEvents() async =>
      answered(<String, dynamic>{'events': <Object>[]});
  @override
  Future<dynamic> getDeliveries({int? webhookId}) async =>
      answered(<String, dynamic>{'deliveries': <Object>[]});

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  testWidgets(
      'a refused part says why and offers nothing to add, and opens when asked again',
      (WidgetTester tester) async {
    final _Desk desk = _Desk();
    await openWithWords(tester, const SecurityScreen(),
        providers: <ChangeNotifierProvider<dynamic>>[
          ChangeNotifierProvider<SecurityController>(
              create: (_) =>
                  SecurityController(securityServiceInterface: desk)),
        ]);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(_refusal), findsOneWidget);
    expect(find.text('لا أحد غيرك بعد'), findsNothing);
    expect(find.text('إضافة شخص'), findsNothing);

    desk.isRefused = false;
    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(_refusal), findsNothing);
    expect(find.text('لا أحد غيرك بعد'), findsOneWidget);
    await tester.pumpAndSettle();
  });
}
