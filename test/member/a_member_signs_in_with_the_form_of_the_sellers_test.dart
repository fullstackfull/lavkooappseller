import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/auth_screen.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/login_screen.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/member_sign_in.dart';
import 'package:syriacosmeticsmanger/features/member/domain/repositories/member_session.dart';
import 'package:syriacosmeticsmanger/features/member/screens/member_shell_screen.dart';

import '../support/a_page_with_words.dart';
import 'support/a_server_with_members.dart';
import 'support/the_app_of_a_member.dart';

/// One form for both. What the server says about who it is decides which app opens, and a server that says nothing about it is
/// answered as it always was.
void main() {
  const String form = 'POST /api/v3/seller/auth/login';

  Future<void> signIn(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField).at(0), 'layan@example.test');
    await tester.enterText(find.byType(TextField).at(1), 'typed-by-hand');
    await tester.tap(find.byType(FilledButton).first);
    await TheAppOfAMember.settle(tester);
  }

  testWidgets(
      'a member comes to the own page, and no token of a seller is kept',
      (WidgetTester tester) async {
    final TheAppOfAMember app = await TheAppOfAMember.start(tester);
    app.server.answers[form] = (
      200,
      <String, Object?>{'token': 'of-a-member', 'signed_in_as': 'member'}
    );
    await app.open(tester, const AuthScreen());
    await signIn(tester);

    expect(find.byType(MemberShellScreen), findsOneWidget);
    expect(TheAppOfAMember.words(tester), contains('ليان الكرمي'));
    expect(app.store.kept, 'of-a-member');
    expect(app.auth.getUserToken(), isEmpty);
    expect(app.auth.isLoggedIn(), isFalse);
    expect(app.server.last('GET page').token, 'Bearer of-a-member');
    expect(app.server.addresses,
        everyElement(anyOf(form, startsWith('GET '), isNot(contains('/api/')))),
        reason: 'nothing of a shop is asked for a member');
    expect(app.server.addresses.where((String one) => one.contains('/api/')),
        <String>[form]);
  });

  testWidgets('the form says that this app knows members',
      (WidgetTester tester) async {
    final TheAppOfAMember app = await TheAppOfAMember.start(tester);
    app.server.refuse(form, 401, code: 'auth-001', message: 'no');
    await app.open(tester, const AuthScreen());
    await signIn(tester);

    expect(
        jsonDecode(jsonEncode(app.server.last(form).body)), <String, Object?>{
      'email': 'layan@example.test',
      'password': 'typed-by-hand',
      'knows_members': 1,
    });
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(app.session.isOpen, isFalse);
  });

  testWidgets('a seller is signed in as before', (WidgetTester tester) async {
    final TheAppOfAMember app = await TheAppOfAMember.start(tester);
    app.server.answers[form] = (200, <String, Object?>{'token': 'of-a-seller'});
    await app.open(tester, const SizedBox());
    final ApiResponse answer = await tester.runAsync(() => app
            .auth.authServiceInterface
            .login(emailAddress: 's@example.test', password: 'typed-by-hand'))
        as ApiResponse;

    expect(MemberSignIn.tokenIn(answer), isNull);
    expect(app.auth.getUserToken(), 'of-a-seller');
    expect(app.store.kept, isNull);
  });

  test('only the word of the server makes somebody a member', () {
    expect(MemberSignIn.tokenIn(answered(<String, Object?>{'token': 'a'})),
        isNull);
    expect(
        MemberSignIn.tokenIn(answered(
            <String, Object?>{'token': 'a', 'signed_in_as': 'seller'})),
        isNull);
    expect(
        MemberSignIn.tokenIn(
            answered(<String, Object?>{'signed_in_as': 'member'})),
        isNull);
    expect(MemberSignIn.tokenIn(answered('a page of a proxy')), isNull);
    expect(
        MemberSignIn.tokenIn(answered(
            <String, Object?>{'token': 'a', 'signed_in_as': 'member'})),
        'a');
  });

  testWidgets('an app that was closed finds its member again',
      (WidgetTester tester) async {
    final TheAppOfAMember app =
        await TheAppOfAMember.start(tester, token: 'kept');

    expect(await GetIt.instance<MemberSession>().restore(), isTrue);
    await app.open(tester, const MemberShellScreen());
    expect(app.server.last('GET page').token, 'Bearer kept');
  });

  testWidgets('a token that is refused leads to the sign-in and says so',
      (WidgetTester tester) async {
    final AServerWithMembers server = AServerWithMembers()
      ..refuseEverybody('انتهى تسجيل دخولك. سجّل الدخول مرة أخرى');
    final TheAppOfAMember app = await TheAppOfAMember.start(tester,
        server: server, token: 'of-a-stopped-member');
    await app.open(tester, const MemberShellScreen());

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(TheAppOfAMember.words(tester),
        contains('انتهى تسجيل دخولك. سجّل الدخول مرة أخرى'));
    expect(app.store.kept, isNull);
    expect(app.session.isOpen, isFalse);
  });

  testWidgets('a part that is not theirs leaves them signed in',
      (WidgetTester tester) async {
    final TheAppOfAMember app =
        await TheAppOfAMember.start(tester, token: 'kept');
    app.server.refuse('GET goods', 403,
        code: 'member-part-not-yours', message: 'هذا الجزء مغلق');
    await app.open(tester, const MemberShellScreen());
    await tester.tap(find.text('منتجاتي'));
    await TheAppOfAMember.settle(tester);

    expect(find.byType(MemberShellScreen), findsOneWidget);
    expect(TheAppOfAMember.words(tester), contains('هذا الجزء مغلق'));
    expect(app.store.kept, 'kept');
  });

  testWidgets('whoever signs out leaves nothing on the phone',
      (WidgetTester tester) async {
    final TheAppOfAMember app =
        await TheAppOfAMember.start(tester, token: 'kept');
    await app.open(tester, const MemberShellScreen());
    await tester.tap(find.byTooltip('الإعدادات'));
    await TheAppOfAMember.settle(tester);
    await tester.tap(find.text('تسجيل الخروج'));
    await TheAppOfAMember.settle(tester);
    await tester.tap(find.text('تسجيل الخروج').last);
    await TheAppOfAMember.settle(tester);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(app.store.kept, isNull);
    expect(app.server.last('POST sign-out').token, 'Bearer kept');
  });

  test('a late refusal of an earlier sign-in ends no new one', () async {
    final AServerWithMembers server = AServerWithMembers()
      ..refuseEverybody('over');
    final AStoreInMemory store = AStoreInMemory('first');
    final MemberSession session = sessionOver(server, store);
    await session.restore();
    final Future<Object?> late = session.ask('page');
    await session.open('second');
    await late;

    expect(session.isOpen, isTrue);
    expect(store.kept, 'second');
  });
}
