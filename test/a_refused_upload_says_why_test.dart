import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/response_model.dart';
import 'package:syriacosmeticsmanger/features/bank_info/domain/repositories/bank_info_repository_interface.dart';
import 'package:syriacosmeticsmanger/features/bank_info/domain/services/bank_info_service.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_body.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_info.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/services/profice_service_interface.dart';
import 'package:syriacosmeticsmanger/helper/api_checker.dart';

import 'support/a_page_with_words.dart';

const String _reason = 'هذا الإجراء يشمل كل أسواق المتجر، وحسابك لا يشملها';

/// How the app says it: it knows the code of this refusal and has words of its own for it.
const String _said = 'حسابك لا يشمل كل الأسواق التي يحتاجها هذا الإجراء';

http.StreamedResponse _refused() => http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(<String, Object>{
        'errors': <Object>[
          <String, String>{'code': 'market_scope', 'message': _reason},
        ],
      }))),
      403,
      reasonPhrase: 'Forbidden',
    );

class _Bank implements BankInfoRepositoryInterface {
  final http.StreamedResponse answer;
  _Bank(this.answer);

  @override
  Future<http.StreamedResponse> updateBank(ProfileInfoModel userInfoModel,
          ProfileBody seller, String token) async =>
      answer;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Profile implements ProfileServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      invocation.memberName == #updateProfile
          ? Future<http.StreamedResponse>.value(_refused())
          : throw UnimplementedError();
}

void main() {
  testWidgets(
      'the bank details that are refused are answered with the reason, not with a number',
      (WidgetTester tester) async {
    await openWithWords(tester, const Scaffold());

    final ResponseModel answer = await tester.runAsync(() async =>
        await BankInfoService(bankInfoRepoInterface: _Bank(_refused()))
                .updateBank(ProfileInfoModel(), ProfileBody(), 't')
            as ResponseModel) as ResponseModel;

    expect(answer.isSuccess, isFalse);
    expect(answer.message, _said);
  });

  testWidgets(
      'the bank details that are kept leave the closing of the form to the form, so the page below it stays',
      (WidgetTester tester) async {
    await openWithWords(tester, const Scaffold(body: Text('details')));
    navigatorKey.currentState!.push(MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('form'))));
    await tester.pumpAndSettle();

    await tester.runAsync(() async => BankInfoService(
            bankInfoRepoInterface: _Bank(
                http.StreamedResponse(Stream<List<int>>.value(<int>[]), 200)))
        .updateBank(ProfileInfoModel(), ProfileBody(), 't'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('form'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });

  testWidgets('a profile that is refused says why',
      (WidgetTester tester) async {
    await openWithWords(tester, const Scaffold());

    await tester.runAsync(() =>
        ProfileController(profileServiceInterface: _Profile())
            .updateUserInfo(ProfileInfoModel(), ProfileBody(), null, 't', ''));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text(_said), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  });

  testWidgets('a page of a proxy is not shown as a reason',
      (WidgetTester tester) async {
    await openWithWords(tester, const Scaffold());

    expect(
        ApiChecker.wordsOf(
            ApiChecker.refusalOf(502, '<html>Bad gateway</html>'),
            tester.element(find.byType(Scaffold))),
        isNot(contains('<')));
    expect(
        ApiChecker.wordsOf(ApiChecker.refusalOf(500, ''),
            tester.element(find.byType(Scaffold))),
        isNotEmpty);
  });
}
