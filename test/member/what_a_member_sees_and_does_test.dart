import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_nav_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/member/controllers/member_controller.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/member_answer.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_beside.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_goods.dart';
import 'package:syriacosmeticsmanger/features/member/screens/member_shell_screen.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/beside_a_product_field.dart';

import 'support/a_server_with_members.dart';
import 'support/the_app_of_a_member.dart';

void main() {
  Future<TheAppOfAMember> open(WidgetTester tester, AServerWithMembers server,
      {String language = 'ar',
      Size size = const Size(390, 844),
      double letters = 1}) async {
    final TheAppOfAMember app = await TheAppOfAMember.start(tester,
        server: server, token: 'kept', size: size, language: language);
    await app.open(tester, const MemberShellScreen(),
        language: language, letters: letters);

    return app;
  }

  Future<void> tap(WidgetTester tester, String words) async {
    await tester.ensureVisible(find.text(words).last);
    await tester.pump();
    await tester.tap(find.text(words).last);
    await TheAppOfAMember.settle(tester);
  }

  /// The last row of the own page, which stands under what a phone shows at once.
  Future<void> reach(WidgetTester tester, String words) async {
    await tester.scrollUntilVisible(find.text(words), 200,
        scrollable: find.byType(Scrollable).hitTestable().first);
    await TheAppOfAMember.settle(tester);
  }

  Future<void> openAdvice(WidgetTester tester,
      [String row = 'نصائح لصفحتي']) async {
    await reach(tester, row);
    await tap(tester, row);
  }

  AServerWithMembers everything({Map<String, Object?>? page}) =>
      AServerWithMembers(page: page)
        ..answers['GET goods'] = (200, theGoods())
        ..answers['GET links'] = (200, theLinks())
        ..answers['GET earnings'] = (200, theEarnings());

  List<String> places(WidgetTester tester) => <String>[
        for (final LavkooNavPlace place in tester
            .widget<LavkooNavBarWidget>(find.byType(LavkooNavBarWidget))
            .places)
          place.label
      ];

  group('the parts the shop switched on', () {
    testWidgets('are all there, and none of a shop',
        (WidgetTester tester) async {
      await open(tester, everything());

      expect(places(tester), <String>['صفحتي', 'منتجاتي', 'روابطي', 'أرباحي']);
    });

    testWidgets('are missing where they are off, and are not asked for',
        (WidgetTester tester) async {
      final AServerWithMembers server = everything(
          page: aPage(parts: <String, bool>{
        'look': false,
        'links': false,
        'earnings': false,
      }));
      await open(tester, server);

      expect(places(tester), <String>['صفحتي', 'منتجاتي']);
      expect(find.text('مظهر صفحتي'), findsNothing);
      expect(server.addresses, <String>['GET page']);
    });

    testWidgets('leave no bar where only the page is left',
        (WidgetTester tester) async {
      await open(
          tester,
          everything(
              page: aPage(parts: <String, bool>{
            'words': false,
            'pictures': false,
            'look': false,
            'goods': false,
            'links': false,
            'earnings': false,
          })));

      expect(find.byType(LavkooNavBarWidget), findsNothing);
      expect(find.text('تعديل صفحتي'), findsNothing);
      expect(TheAppOfAMember.words(tester), contains('ليان الكرمي'));
    });
  });

  group('the way to the customers', () {
    testWidgets('a draft is sent to the shop', (WidgetTester tester) async {
      final AServerWithMembers server = everything(
          page: aPage(state: 'draft', written: <String>['النصوص', 'المنتجات']))
        ..answers['POST page/send'] = (
          200,
          <String, Object?>{
            'message': 'وصلت تعديلاتك إلى المتجر',
            'state': aPage(state: 'waiting', written: <String>['النصوص']),
          }
        );
      await open(tester, server);
      expect(TheAppOfAMember.words(tester), contains('لم تُرسل التعديلات بعد'));
      await tap(tester, 'إرسال إلى المتجر');

      expect(TheAppOfAMember.words(tester),
          contains('تعديلاتك قيد مراجعة المتجر'));
      expect(find.text('إرسال إلى المتجر'), findsNothing);
      // While the shop decides nothing is written: the way to the words is shut.
      await tap(tester, 'النصوص والصور');
      expect(find.byType(TextField), findsNothing);
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('what the shop says to it stands on the page',
        (WidgetTester tester) async {
      await open(
          tester,
          everything(
              page: aPage(
                  state: 'sent_back',
                  written: <String>['الصور'],
                  reason: 'الصورة العلوية غير واضحة')));

      expect(
          TheAppOfAMember.words(tester),
          containsAll(
              <String>['يطلب المتجر تعديلًا', 'الصورة العلوية غير واضحة']));
    });

    testWidgets(
        'words are kept in every language, and a fault stands at its field',
        (WidgetTester tester) async {
      final AServerWithMembers server = everything()
        ..answers['POST page'] = (
          422,
          <String, Object?>{
            'message': 'x',
            'errors': <String, Object?>{
              'words.sa.name': <String>['اكتب اسمك'],
            },
          }
        );
      await open(tester, server);
      await tap(tester, 'النصوص والصور');
      await tester.enterText(find.byType(TextField).first, '');
      await tester.pump();
      await tap(tester, 'حفظ كمسودة');

      expect(TheAppOfAMember.words(tester), contains('اكتب اسمك'));
      final FormData sent = server.last('POST page').body! as FormData;
      expect(<String, String>{
        for (final MapEntry<String, String> field in sent.fields)
          field.key: field.value
      }, containsPair('words[en][name]', 'Layan Karmi'));
      await tester.pump(const Duration(seconds: 6));
    });
  });

  group('the accounts on social networks', () {
    testWidgets('are not offered while the shop has them off',
        (WidgetTester tester) async {
      await open(tester, everything());
      expect(find.text('حساباتي على شبكات التواصل'), findsNothing);
    });

    testWidgets('are sent as they were written, and a fault stands at its own',
        (WidgetTester tester) async {
      final AServerWithMembers server =
          everything(page: aPage(networks: theNetworks()))
            ..answers['POST networks'] = (
              422,
              <String, Object?>{
                'errors': <String, Object?>{
                  'networks.x': <String>['هذا ليس حسابًا هناك'],
                },
              }
            );
      await open(tester, server);
      await reach(tester, 'حساباتي على شبكات التواصل');
      await tap(tester, 'حساباتي على شبكات التواصل');
      await tester.enterText(find.byType(TextField).last, '@layan');
      await tester.pump();
      await tap(tester, 'حفظ كمسودة');

      expect(server.last('POST networks').body, <String, Object?>{
        'networks': <String, String>{
          'instagram': 'https://www.instagram.com/layan.k',
          'x': '@layan',
        },
      });
      expect(TheAppOfAMember.words(tester), contains('هذا ليس حسابًا هناك'));
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('can be written while the shop decides, where it does not ask',
        (WidgetTester tester) async {
      await open(
          tester,
          everything(
              page: aPage(
                  state: 'waiting', networks: theNetworks(waits: false))));
      await reach(tester, 'حساباتي على شبكات التواصل');
      await tap(tester, 'حساباتي على شبكات التواصل');
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.text('حفظ'), findsOneWidget);
    });
  });

  group('a picture or a film beside a product', () {
    Map<String, Object?> kept() => <String, Object?>{
          'message': 'حُفظت',
          'state': aPage(state: 'draft', written: <String>['المنتجات']),
          ...theGoodsWithAFilm(),
        };

    Future<AServerWithMembers> openTheFirst(WidgetTester tester,
        {bool isOn = true}) async {
      final AServerWithMembers server = everything()
        ..answers['GET goods'] = (200, isOn ? theGoodsWithAFilm() : theGoods())
        ..answers['POST goods/11'] = (200, kept());
      await open(tester, server);
      await tap(tester, 'منتجاتي');
      await tap(tester, 'روتيني الصباحي للبشرة الجافة');
      await tap(tester, 'غسول رغوي لطيف بخلاصة الشوفان');

      return server;
    }

    testWidgets('is not offered while the shop has it off',
        (WidgetTester tester) async {
      await openTheFirst(tester, isOn: false);
      expect(find.byType(BesideAProductField), findsNothing);
    });

    testWidgets('is exchanged for a link, and only of the product it was for',
        (WidgetTester tester) async {
      final AServerWithMembers server = await openTheFirst(tester);
      expect(find.text('فيديو'), findsOneWidget);
      await tester.enterText(
          find.byType(TextField).hitTestable().last, 'https://youtu.be/abc');
      await tester.pump();
      await tap(tester, 'حفظ');
      await tap(tester, 'حفظ كمسودة');

      final List<Map<String, Object?>> sent = (server
              .last('POST goods/11')
              .body! as Map<String, Object?>)['products']!
          as List<Map<String, Object?>>;
      expect(sent.first['beside_link'], 'https://youtu.be/abc');
      expect(sent[1].keys, <String>['id', 'says', 'step']);
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('is taken away', (WidgetTester tester) async {
      final AServerWithMembers server = await openTheFirst(tester);
      await tester.tap(find.byTooltip('إزالة'));
      await tester.pump();
      await tap(tester, 'حفظ');
      await tap(tester, 'حفظ كمسودة');

      final List<Map<String, Object?>> sent = (server
              .last('POST goods/11')
              .body! as Map<String, Object?>)['products']!
          as List<Map<String, Object?>>;
      expect(sent.first['without_beside'], isTrue);
      await tester.pump(const Duration(seconds: 6));
    });

    test('a file of the phone makes the list a form', () async {
      final File picture =
          File('${Directory.systemTemp.createTempSync('beside').path}/face.png')
            ..writeAsBytesSync(<int>[1, 2, 3]);
      addTearDown(() => picture.parent.deleteSync(recursive: true));
      final AServerWithMembers server = everything()
        ..answers['POST goods'] = (200, kept());
      final MemberController desk =
          MemberController(sessionOver(server, AStoreInMemory())..open('kept'));
      await desk.saveList(OwnList(
          id: null,
          kind: 'picks',
          heading: '',
          isShown: false,
          words: const <String, Map<String, String>>{
            'sa': <String, String>{'title': 'أنصح بها'}
          },
          products: <OwnProduct>[
            const OwnProduct(id: 1, name: '', picture: ''),
            const OwnProduct(id: 2, name: '', picture: '')
                .withBeside(OwnBeside.file(picture.path)),
          ]));

      final FormData sent = server.last('POST goods').body! as FormData;
      expect(<String, String>{
        for (final MapEntry<String, String> field in sent.fields)
          field.key: field.value
      }, <String, String>{
        'kind': 'picks',
        'is_shown': '0',
        'words[sa][title]': 'أنصح بها',
        'products[0][id]': '1',
        'products[0][says]': '',
        'products[0][step]': '',
        'products[1][id]': '2',
        'products[1][says]': '',
        'products[1][step]': '',
      });
      expect(sent.files.single.key, 'products[1][beside]');
    });
  });

  group('the products', () {
    testWidgets('are put in another order and kept whole',
        (WidgetTester tester) async {
      final AServerWithMembers server = everything()
        ..answers['POST goods/11'] = (
          200,
          <String, Object?>{
            'message': 'حُفظت',
            'state': aPage(state: 'draft', written: <String>['المنتجات']),
            ...theGoods(),
          }
        );
      await open(tester, server);
      await tap(tester, 'منتجاتي');
      await tap(tester, 'روتيني الصباحي للبشرة الجافة');
      await tester.tap(find.byIcon(Icons.more_vert_rounded).at(1));
      await TheAppOfAMember.settle(tester);
      await tap(tester, 'نقل لأعلى');
      await tap(tester, 'حفظ كمسودة');

      final Map<String, Object?> sent =
          server.last('POST goods/11').body! as Map<String, Object?>;
      expect(<Object?>[
        for (final Map<String, Object?> product
            in sent['products']! as List<Map<String, Object?>>)
          product['id']
      ], <int>[
        502,
        501,
        503
      ]);
      expect(sent['kind'], 'routine');
      expect(TheAppOfAMember.words(tester), contains('لم تُرسل التعديلات بعد'));
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('are found by a word and added once, up to what a list holds',
        (WidgetTester tester) async {
      final AServerWithMembers server = everything()
        ..answers['GET goods/find'] = (
          200,
          <String, Object?>{
            'goods': <Object?>[
              <String, Object?>{'id': 501, 'name': 'غسول', 'picture': ''},
              <String, Object?>{'id': 601, 'name': 'قناع', 'picture': ''},
              <String, Object?>{'id': 602, 'name': 'تونر', 'picture': ''},
            ],
          }
        );
      await open(tester, server);
      await tap(tester, 'منتجاتي');
      await tap(tester, 'روتيني الصباحي للبشرة الجافة');
      await tap(tester, 'إضافة منتج');
      expect(find.byTooltip('إضافة'), findsNWidgets(2),
          reason: 'one of the three stands in the list');
      await tester.tap(find.byTooltip('إضافة').first);
      await TheAppOfAMember.settle(tester);

      final Iterable<IconButton> left = tester
          .widgetList<IconButton>(find.descendant(
              of: find.byTooltip('إضافة'), matching: find.byType(IconButton)))
          .followedBy(tester.widgetList<IconButton>(find.ancestor(
              of: find.byTooltip('إضافة'), matching: find.byType(IconButton))));
      expect(left, isNotEmpty);
      expect(left.map((IconButton one) => one.onPressed), everyElement(isNull),
          reason: 'four is the most this server allows');
    });
  });

  group('a page is sent to somebody', () {
    testWidgets('by the address the shop gives for it, a page of theirs each',
        (WidgetTester tester) async {
      final List<Object?> sent = <Object?>[];
      const MethodChannel sheet =
          MethodChannel('dev.fluttercommunity.plus/share');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(sheet,
          (MethodCall call) async {
        sent.add((call.arguments as Map<Object?, Object?>)['text']);

        return 'sent';
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(sheet, null));
      final AServerWithMembers server = everything()
        ..answers['POST share'] = (
          200,
          <String, Object?>{'address': 'https://shop.example.test/go/aw9znxs'}
        );
      await open(tester, server);
      await tap(tester, 'شارك صفحتي');
      expect(
          server.last('POST share').body, <String, Object?>{'opens': 'page-0'});

      await tap(tester, 'منتجاتي');
      expect(find.byTooltip('مشاركة'), findsOneWidget,
          reason: 'the hidden list is not sent to anybody');
      await tester.tap(find.byTooltip('مشاركة'));
      await TheAppOfAMember.settle(tester);
      expect(server.last('POST share').body,
          <String, Object?>{'opens': 'list-11'});
      expect(sent, everyElement('https://shop.example.test/go/aw9znxs'));
      expect(sent, hasLength(2));

      server.refuse('POST share', 422, message: 'لا يراها الزبائن بعد');
      await tester.tap(find.byTooltip('مشاركة'));
      await TheAppOfAMember.settle(tester);
      expect(sent, hasLength(2));
      expect(TheAppOfAMember.words(tester), contains('لا يراها الزبائن بعد'));
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('and not at all where an older shop does not say it may be',
        (WidgetTester tester) async {
      final Map<String, Object?> page = aPage();
      (page['page']! as Map<String, Object?>).remove('share');
      await open(tester, everything(page: page));

      expect(find.text('شارك صفحتي'), findsNothing);
    });
  });

  group('links and figures', () {
    testWidgets('say too few instead of a small number, and copy a link',
        (WidgetTester tester) async {
      String? copied;
      await open(tester, everything());
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform, (MethodCall call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map<Object?, Object?>)['text'] as String?;
        }
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null));
      await tap(tester, 'روابطي');

      expect(TheAppOfAMember.words(tester), contains('38'));
      expect(TheAppOfAMember.words(tester).join('|'), contains('أقل من 5'));
      await tester.ensureVisible(find.byTooltip('نسخ').first);
      await tester.tap(find.byTooltip('نسخ').first);
      await TheAppOfAMember.settle(tester);
      expect(copied, 'https://shop.example.test/go/aw9znxs');
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('are made only where the shop lets them make one',
        (WidgetTester tester) async {
      await open(
          tester,
          everything(page: aPage(parts: <String, bool>{'new_links': false}))
            ..answers['GET links'] = (200, theLinks(isMadeByThem: false)));
      await tap(tester, 'روابطي');

      expect(find.byTooltip('رابط جديد'), findsNothing);
    });
  });

  group('earnings', () {
    testWidgets('stand in the currency the server names, never in one sum',
        (WidgetTester tester) async {
      await open(tester, everything());
      await tap(tester, 'أرباحي');

      final String all = TheAppOfAMember.words(tester).join('|');
      expect(all, allOf(contains('642.05'), contains('11.825')));
      expect(all, isNot(contains('653.8')));
      expect(all, contains('410.50'));
      // Every amount says what money it is.
      for (final String words in TheAppOfAMember.words(tester)
          .where((String one) => RegExp(r'\d\.\d{2}').hasMatch(one))) {
        expect(words, matches(RegExp(r'(SAR|KWD|SR|ر\.س|د\.ك)')));
      }
    });

    testWidgets('of a trial owe nothing and say so',
        (WidgetTester tester) async {
      await open(
          tester,
          everything()
            ..answers['GET earnings'] = (200, theEarnings(isTrial: true)));
      await tap(tester, 'أرباحي');

      expect(TheAppOfAMember.words(tester), contains('هذه فترة تجريبية'));
      expect(find.text('دُفعت لك'), findsNothing);
    });

    test('are read on, page after page', () async {
      final AServerWithMembers server = everything();
      final MemberController desk =
          MemberController(sessionOver(server, AStoreInMemory())..open('kept'));
      await desk.readEarnings();
      server.answers['GET earnings'] = (200, theEarnings(page: 2));
      await desk.readMoreEarnings();
      await desk.readMoreEarnings();

      expect(desk.earnings!.lines, hasLength(6));
      expect(server.last('GET earnings').query, <String, String>{'page': '2'});
      expect(server.asked, hasLength(2));
    });
  });

  group('advice', () {
    AServerWithMembers advised() =>
        everything(page: aPage(parts: <String, bool>{'advice': true}))
          ..answers['GET advice'] = (200, theAdvice());

    testWidgets('is not offered and not asked for while the shop has it off',
        (WidgetTester tester) async {
      final AServerWithMembers server = everything();
      await open(tester, server);

      expect(find.text('نصائح لصفحتي'), findsNothing);
      expect(server.addresses, isNot(contains('GET advice')));
    });

    testWidgets('stands with its figures, and opens a list nobody has kept',
        (WidgetTester tester) async {
      final AServerWithMembers server = advised()
        ..answers['POST goods'] =
            (200, <String, Object?>{'message': 'حُفظت', 'state': aPage()});
      await open(tester, server);
      await openAdvice(tester);

      expect(
          TheAppOfAMember.words(tester),
          containsAll(<String>[
            'اجمع هذين المنتجين في مجموعة واحدة',
            '14',
            'طلبات فيها المنتجان',
          ]));
      await tap(tester, 'ضعها في قائمة جديدة');
      expect(find.text('غسول رغوي لطيف بخلاصة الشوفان'), findsOneWidget);
      expect(find.text('كريم مرطب بزبدة الشيا'), findsOneWidget);
      // Nothing was told to the shop by reading it or by opening the form.
      expect(server.addresses.where((String one) => one.startsWith('POST')),
          isEmpty);
    });

    testWidgets('leads to the links with a way back, and nowhere it cannot',
        (WidgetTester tester) async {
      await open(tester, advised());
      await openAdvice(tester);
      await tester.drag(
          find.byType(Scrollable).hitTestable().last, const Offset(0, -900));
      await TheAppOfAMember.settle(tester);

      expect(find.text('نصيحة من متجر أحدث'), findsOneWidget);
      expect(find.text('افتح شيئًا آخر'), findsNothing);
      await tap(tester, 'افتح الروابط');
      expect(TheAppOfAMember.words(tester), contains('38'));
      await tester.tap(find.byIcon(Icons.arrow_back_ios).last);
      await TheAppOfAMember.settle(tester);
      expect(find.text('افتح الروابط'), findsOneWidget);
    });

    testWidgets('opens no form while the shop is deciding',
        (WidgetTester tester) async {
      await open(
          tester,
          everything(
              page: aPage(
                  state: 'waiting', parts: <String, bool>{'advice': true}))
            ..answers['GET advice'] = (200, theAdvice()));
      await openAdvice(tester);

      expect(
          tester
              .widget<FilledButton>(find.ancestor(
                  of: find.text('ضعها في قائمة جديدة'),
                  matching: find.byType(FilledButton)))
              .onPressed,
          isNull);
    });

    for (final (String language, double letters) in <(String, double)>[
      ('ar', 1),
      ('en', 1.3)
    ]) {
      testWidgets('fits a small phone in $language',
          (WidgetTester tester) async {
        await open(tester, advised(),
            language: language, size: const Size(320, 568), letters: letters);
        await openAdvice(
            tester, language == 'ar' ? 'نصائح لصفحتي' : 'Advice for my page');
        expect(tester.takeException(), isNull);
        await tester.drag(
            find.byType(Scrollable).hitTestable().last, const Offset(0, -900));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
      });
    }
  });

  // The eleventh thing the owner asked for: what one shop chose is what its app draws, and nothing else.
  testWidgets('two shops with other settings are two other apps',
      (WidgetTester tester) async {
    await open(
        tester,
        everything(
            page: aPage(parts: <String, bool>{
          'pictures': false,
          'look': false,
          'links': false,
        })));
    expect(places(tester), <String>['صفحتي', 'منتجاتي', 'أرباحي']);
    expect(find.text('النصوص'), findsOneWidget);
    expect(find.text('مظهر صفحتي'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await GetIt.instance.reset();
    await open(
        tester,
        everything(
            page: aPage(parts: <String, bool>{
          'words': false,
          'goods': false,
          'earnings': false,
          'advice': true,
        })));
    expect(places(tester), <String>['صفحتي', 'روابطي']);
    expect(find.text('الصور'), findsOneWidget);
    expect(find.text('مظهر صفحتي'), findsOneWidget);
    await reach(tester, 'نصائح لصفحتي');
    expect(find.text('نصائح لصفحتي'), findsOneWidget);
  });

  test('a part that was not read is no empty one, and a new list has no number',
      () async {
    final AServerWithMembers server = everything()..refuse('GET goods', 500);
    final MemberController desk =
        MemberController(sessionOver(server, AStoreInMemory())..open('kept'));
    await desk.readGoods();
    expect(desk.goods, isNull);
    expect(desk.whyNotRead(MemberPart.goods), 'server_error');

    server.answers['POST goods'] =
        (200, <String, Object?>{'message': 'kept', 'state': aPage()});
    final MemberAnswer answer = await desk.saveList(const OwnList(
        id: null,
        kind: 'picks',
        heading: '',
        isShown: true,
        words: <String, Map<String, String>>{},
        products: <OwnProduct>[]));
    expect(answer.isTaken, isTrue);
  });

  for (final (String language, Size size, double letters)
      in <(String, Size, double)>[
    ('ar', const Size(320, 568), 1),
    ('en', const Size(320, 568), 1),
    ('ar', const Size(360, 740), 1.3),
    ('en', const Size(390, 844), 1.3),
  ]) {
    testWidgets(
        'every page fits a phone of ${size.width.toInt()} in $language at $letters',
        (WidgetTester tester) async {
      await open(
          tester,
          everything(
              page: aPage(
                  state: 'draft', written: <String>['النصوص', 'المنتجات'])),
          language: language,
          size: size,
          letters: letters);
      expect(tester.takeException(), isNull);
      for (int place = 1; place < 4; place++) {
        tester
            .widget<LavkooNavBarWidget>(find.byType(LavkooNavBarWidget))
            .onTap(place);
        await TheAppOfAMember.settle(tester);
        expect(tester.takeException(), isNull);
        final Finder list = find.byType(Scrollable).hitTestable();
        if (list.evaluate().isNotEmpty) {
          await tester.drag(list.last, const Offset(0, -900));
          await tester.pump(const Duration(seconds: 1));
          expect(tester.takeException(), isNull);
        }
      }
    });
  }
}
