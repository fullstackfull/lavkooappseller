import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/domain/services/auth_service_interface.dart';
import 'package:syriacosmeticsmanger/features/bank_info/controllers/bank_info_controller.dart';
import 'package:syriacosmeticsmanger/features/bank_info/domain/services/bank_info_service_interface.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/repositories/profile_repository.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/services/profile_service.dart';
import 'package:syriacosmeticsmanger/features/profile/screens/profile_screen.dart';

import 'market_selector/support/market_support.dart';
import 'market_selector/support/recording_adapter.dart';
import 'support/a_page_with_words.dart';

const String _sentence =
    'Enter your present password too, or sign in again and make the change within 15 minutes.';
const String _present = 'the old one';
const String _new = 'Another1!x';

class _Repository extends ProfileRepository {
  _Repository({required super.dioClient, required super.sharedPreferences});

  @override
  Future<ApiResponse> getSellerInfo() async => answered(<String, Object>{
        'id': 7,
        'f_name': 'Sara',
        'l_name': 'Example',
        'phone': '+966500000000',
        'email': 'sara@example.test',
        'pos_status': 0,
        'free_delivery_status': 0,
      });
}

class _Auth implements AuthServiceInterface {
  @override
  String getUserToken() => 'pass';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Bank implements BankInfoServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The page of the seller's account over the form the app sends. The shop saves another password only with the present one.
void main() {
  late List<Map<String, String>> sent;
  late bool wantsIt;

  final Map<String, dynamic> language =
      jsonDecode(File('assets/language/en.json').readAsStringSync())
          as Map<String, dynamic>;
  String words(String key) => language[key] as String;

  Future<void> open(WidgetTester tester) async {
    sent = <Map<String, String>>[];
    wantsIt = true;
    tester.view
      ..physicalSize = const Size(420, 1800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final SharedPreferences settings = await preferencesWith();
    final ProfileController profile = ProfileController(
        profileServiceInterface: ProfileService(
            profileRepoInterface: _Repository(
                dioClient: clientOn(settings, RecordingAdapter()),
                sharedPreferences: settings)));
    await profile.getSellerInfo();
    await openWithWords(tester, const Scaffold(body: Text('below')),
        locale: const Locale('en', 'US'),
        providers: [
          ChangeNotifierProvider<ProfileController>.value(value: profile),
          ChangeNotifierProvider<AuthController>(
              create: (_) => AuthController(authServiceInterface: _Auth())),
          ChangeNotifierProvider<BankInfoController>(
              create: (_) =>
                  BankInfoController(bankInfoServiceInterface: _Bank())),
        ]);
    Navigator.of(tester.element(find.text('below')))
        .push(MaterialPageRoute<void>(builder: (_) => const ProfileScreen()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Finder field(String name) => find.byWidgetPredicate(
      (Widget one) => one is LavkooFieldWidget && one.name == words(name));

  Future<void> write(WidgetTester tester, String name, String text) async {
    await tester.enterText(
        find.descendant(of: field(name), matching: find.byType(TextField)),
        text);
    await tester.pump();
  }

  Future<void> save(WidgetTester tester) => http.runWithClient(() async {
        await tester.tap(find.byType(LavkooBusyButtonWidget));
        for (int turn = 0; turn < 5; turn++) {
          await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 20)));
          await tester.pump(const Duration(milliseconds: 300));
        }
      },
          () => MockClient.streaming((http.BaseRequest request, _) async {
                final Map<String, String> fields =
                    (request as http.MultipartRequest).fields;
                sent.add(fields);
                final bool isRefused = wantsIt &&
                    fields.containsKey('password') &&
                    fields['current_password'] != _present;

                return http.StreamedResponse(
                    Stream<List<int>>.value(utf8.encode(jsonEncode(isRefused
                        ? <String, Object>{
                            'message': _sentence,
                            'errors': <Object>[
                              <String, String>{
                                'error_code': 'current_password',
                                'message': _sentence,
                              }
                            ]
                          }
                        : 'saved'))),
                    isRefused ? 403 : 200);
              }));

  testWidgets('a shop that wants none is asked as ever', (tester) async {
    await open(tester);
    wantsIt = false;
    expect(field('present_password'), findsNothing);
    await write(tester, 'new_password', _new);
    await write(tester, 'confirm_password', _new);
    await save(tester);
    expect(sent.single['password'], _new);
    expect(sent.single, isNot(contains('current_password')));
    expect(find.byType(ProfileScreen), findsNothing);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('another name alone is saved without it', (tester) async {
    await open(tester);
    await write(tester, 'first_name', 'Noura');
    await save(tester);
    expect(sent.single, isNot(contains('current_password')));
    expect(find.byType(ProfileScreen), findsNothing);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('the field stands there once the shop wants it, and why',
      (tester) async {
    await open(tester);
    await write(tester, 'first_name', 'Noura');
    await write(tester, 'new_password', _new);
    await write(tester, 'confirm_password', _new);
    await save(tester);
    expect(field('present_password'), findsOneWidget);
    expect(
        find.descendant(
            of: field('present_password'), matching: find.text(_sentence)),
        findsOneWidget);
    expect(find.text('Noura'), findsOneWidget, reason: 'what was typed stays');

    // Whoever signed in again meanwhile needs none: the same press sends what stands there.
    await save(tester);
    expect(sent, hasLength(2));
    expect(sent.last['password'], _new);
    expect(sent.last, isNot(contains('current_password')));

    await write(tester, 'present_password', _present);
    await save(tester);
    expect(sent.last['current_password'], _present);
    expect(sent.last['password'], _new);
    expect(sent.last['f_name'], 'Noura');
    expect(find.byType(ProfileScreen), findsNothing);
    await tester.pump(const Duration(seconds: 10));
  });
}
