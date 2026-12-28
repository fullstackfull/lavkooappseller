import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/helper/refused_for_good.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/served_words.dart';

import '../support/a_page_with_words.dart';

void main() {
  test('the server names a refusal because of who asks by its code', () {
    expect(
        RefusedForGood.wordsIn(<String, Object>{
          'errors': <Object>[
            <String, String>{'code': 'permission', 'message': 'in its words'}
          ]
        }),
        'refused_your_role_does_not_allow_this');
    expect(
        RefusedForGood.wordsIn(<String, Object>{
          'errors': <Object>[
            <String, String>{'code': 'amount', 'message': 'in its words'}
          ]
        }),
        isNull);
    expect(RefusedForGood.wordsIn('a sentence'), isNull);
    expect(
        RefusedForGood.wordsIn(<String, Object>{'errors': <Object>[]}), isNull);
  });

  testWidgets('a page nobody else may read offers no second try',
      (WidgetTester tester) async {
    Widget told(String why) => Material(
          child: Builder(
              builder: (BuildContext context) => LavkooUnreadWidget(
                  why: getTranslated(why, context)!, again: () {})),
        );

    await openWithWords(tester, told('refused_only_the_owner_may_do_this'));
    expect(find.text('هذا متاح لصاحب الحساب فقط'), findsOneWidget);
    expect(find.text('إعادة المحاولة'), findsNothing);
    expect(find.textContaining('يستطيع صاحب المتجر'), findsOneWidget);

    await openWithWords(
        tester, told('refused_your_account_does_not_reach_every_market'));
    expect(find.textContaining('إدارة المنصة'), findsOneWidget,
        reason: 'the owner of the shop may be the one who is refused');
    expect(find.textContaining('يستطيع صاحب المتجر'), findsNothing);

    await openWithWords(tester, told('connection_timeout'));
    expect(find.byType(OutlinedButton), findsOneWidget,
        reason: 'what may go right the next time is asked for again');
  });

  testWidgets('the words the server sends in English are read in Arabic',
      (WidgetTester tester) async {
    late BuildContext page;
    await openWithWords(tester, Builder(builder: (BuildContext context) {
      page = context;

      return const SizedBox();
    }));

    expect(ServedWords.ofKind('Burgundy-50ml', page), 'عنابي-50ml');
    expect(ServedWords.ofShade('Rose Gold', page), 'ذهبي وردي');
    expect(ServedWords.ofShade('Umbra 7', page), 'Umbra 7');
    expect(ServedWords.ofActor('System', page), 'النظام');
    expect(ServedWords.ofActor('Huda', page), 'Huda');
    expect(getTranslated('unauthorized', page), contains('سجّل الدخول'));
  });
}
