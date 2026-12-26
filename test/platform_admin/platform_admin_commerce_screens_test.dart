import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_select_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_step_up_dialog.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_changes_widget.dart';

import 'support/management_shell.dart';
import 'support/scripted_adapter.dart';

/// Prices, stock, offers, coupons and sets of products from the phone (F-048), through the real layers of the app,
/// against the answers of the backend's own contract files.
void main() {
  Map<Object?, Object?> bodyOf(RecordedRequest request) =>
      request.data! as Map<Object?, Object?>;

  Map<String, String> formOf(RecordedRequest request) =>
      Map<String, String>.fromEntries((request.data! as FormData).fields);

  /// The answer [name] of the contract with something in its `data` said otherwise.
  ServerAnswer changed(
      String name, void Function(Map<String, dynamic> data) change) {
    final Map<String, dynamic> body = Map<String, dynamic>.from(
        ManagementShell.management(name).body! as Map);
    final Map<String, dynamic> data =
        Map<String, dynamic>.from(body['data'] as Map);
    change(data);

    return (status: 200, body: <String, Object?>{...body, 'data': data});
  }

  Future<ManagementShell> openPart(WidgetTester tester, IconData icon,
      {ManagementShell? shell}) async {
    final ManagementShell opened = shell ?? await ManagementShell.signIn();
    await opened.pump(tester);
    await ManagementShell.open(tester, icon);
    return opened;
  }

  Future<ManagementShell> openProduct(WidgetTester tester,
      {ManagementShell? shell}) async {
    final ManagementShell opened =
        await openPart(tester, Icons.shopping_bag_outlined, shell: shell);
    await ManagementShell.press(tester, find.text('Rose serum'));
    return opened;
  }

  Future<ManagementShell> openFigures(WidgetTester tester,
      {ManagementShell? shell}) async {
    final ManagementShell opened = await openProduct(tester, shell: shell);
    await ManagementShell.press(
        tester, ManagementShell.button('Price and stock'));
    return opened;
  }

  Finder inDialog(String words) =>
      find.descendant(of: find.byType(Dialog), matching: find.text(words));

  bool canPress(WidgetTester tester, String label) =>
      tester
          .widget<ButtonStyleButton>(ManagementShell.button(label).last)
          .onPressed !=
      null;

  Future<void> chooseReason(WidgetTester tester, String reason) async {
    await ManagementShell.press(
        tester, find.byType(LavkooSelectWidget<String>).last);
    await ManagementShell.press(tester, find.text(reason).last);
  }

  Future<void> typePrice(WidgetTester tester, String price) async {
    await ManagementShell.type(tester, 'Price (KWD)', price);
    await ManagementShell.settle(tester);
  }

  group('the price of a product', () {
    testWidgets(
        'is changed after what it was and what it becomes is agreed to, and carries what was on the page',
        (WidgetTester tester) async {
      final ManagementShell shell = await openFigures(tester);
      expect(canPress(tester, 'Change the price'), isFalse,
          reason: 'nothing was changed yet');
      await typePrice(tester, '4.25');
      await ManagementShell.press(
          tester, ManagementShell.button('Change the price'));

      expect(find.byType(PlatformChangesWidget), findsOneWidget);
      expect(inDialog('5.000 KWD'), findsOneWidget);
      expect(inDialog('4.250 KWD'), findsOneWidget);
      expect(shell.writes, isEmpty, reason: 'nothing is written before a yes');
      await ManagementShell.agree(tester);

      expect(
          bodyOf(shell.sent('POST /own-products/700/price').single),
          <String, Object?>{
            'price': '4.250',
            'discount': '0.000',
            'discount_type': 'flat',
            'seen': <String, Object?>{
              'price': '5.000',
              'discount': '0.000',
              'discount_type': 'flat',
            },
          });
    });

    testWidgets('stays as it is when the question is turned down',
        (WidgetTester tester) async {
      final ManagementShell shell = await openFigures(tester);
      await typePrice(tester, '4.25');
      await ManagementShell.press(
          tester, ManagementShell.button('Change the price'));
      await ManagementShell.press(tester, inDialog('Cancel'));

      expect(find.byType(Dialog), findsNothing);
      expect(shell.writes, isEmpty);
    });

    testWidgets('typed another way is no change', (WidgetTester tester) async {
      await openFigures(tester);
      await typePrice(tester, '05');

      expect(canPress(tester, 'Change the price'), isFalse);
    });

    testWidgets('is not said to be changed before the server says so',
        (WidgetTester tester) async {
      final ManagementShell shell = await openFigures(tester);
      final Completer<void> answer =
          shell.holdBack('POST /own-products/700/price');
      await typePrice(tester, '4.25');
      await ManagementShell.press(
          tester, ManagementShell.button('Change the price'));
      await ManagementShell.agree(tester);

      expect(shell.sent('POST /own-products/700/price'), hasLength(1));
      expect(find.text('Saved'), findsNothing);
      expect(canPress(tester, 'Change the price'), isFalse,
          reason: 'it is not sent twice while the first is on its way');

      answer.complete();
      await ManagementShell.settle(tester);
      expect(find.text('Saved'), findsOneWidget);
    });

    testWidgets(
        'that changed meanwhile is refused, and the page is read again when asked',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('POST /own-products/700/price', <ServerAnswer>[
        ManagementShell.management('error_product_price_changed')
      ]);
      await openFigures(tester, shell: shell);
      await typePrice(tester, '4.25');
      await ManagementShell.press(
          tester, ManagementShell.button('Change the price'));
      await ManagementShell.agree(tester);

      expect(find.text('The price changed after you opened this page'),
          findsOneWidget);
      expect(find.textContaining('Nothing of yours was saved'), findsOneWidget);
      expect(find.text('Saved'), findsNothing);

      shell.answer('GET /own-products/700/figures', <ServerAnswer>[
        changed('own_product_figures',
            (Map<String, dynamic> data) => data['price'] = '6.000')
      ]);
      await ManagementShell.press(
          tester, ManagementShell.button('Read it again'));
      expect(shell.sent('GET /own-products/700/figures'), hasLength(2));
      expect(find.text('The price changed after you opened this page'),
          findsNothing);

      await typePrice(tester, '4.25');
      await ManagementShell.press(
          tester, ManagementShell.button('Change the price'));
      expect(inDialog('6.000 KWD'), findsOneWidget);
    });

    testWidgets('asks for a second factor proved a moment ago, and goes on',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('POST /own-products/700/price', <ServerAnswer>[
        ManagementShell.management('error_step_up_required_sooner'),
        ManagementShell.management('own_product_figures'),
      ]);
      await openFigures(tester, shell: shell);
      await typePrice(tester, '4.25');
      await ManagementShell.press(
          tester, ManagementShell.button('Change the price'));
      await ManagementShell.agree(tester);

      final Finder asked = find.byType(PlatformAdminStepUpDialog);
      expect(asked, findsOneWidget);
      expect(find.text('Saved'), findsNothing);
      await tester.enterText(
          find.descendant(of: asked, matching: find.byType(TextField)),
          '123456');
      await tester.pump();
      await ManagementShell.press(
          tester,
          find
              .descendant(
                  of: asked,
                  matching: find.byWidgetPredicate(
                      (Widget widget) => widget is ButtonStyleButton))
              .last);

      expect(shell.sent('POST /own-products/700/price'), hasLength(2));
      expect(find.text('Saved'), findsOneWidget);
    });

    testWidgets('is only read by a grant that cannot change it',
        (WidgetTester tester) async {
      await openFigures(tester,
          shell: await ManagementShell.signIn(
              without: <PlatformCapability>{PlatformCapability.productPrices}));

      expect(ManagementShell.button('Change the price'), findsNothing);
      expect(ManagementShell.button('Change the stock'), findsOneWidget);
    });

    testWidgets('is not shown at all to a grant that cannot read it',
        (WidgetTester tester) async {
      await openProduct(tester,
          shell: await ManagementShell.signIn(without: <PlatformCapability>{
            PlatformCapability.productFigures
          }));

      expect(ManagementShell.button('Price and stock'), findsNothing);
    });
  });

  group('the stock of a product', () {
    testWidgets(
        'says what is held, and is changed with its reason and what was on the page',
        (WidgetTester tester) async {
      final ManagementShell shell = await openFigures(tester);
      expect(find.text('Held for orders'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);

      await ManagementShell.type(tester, 'New stock', '15');
      await ManagementShell.settle(tester);
      expect(canPress(tester, 'Change the stock'), isFalse,
          reason: 'a change of stock says why');
      await chooseReason(tester, 'Damaged');
      await ManagementShell.press(
          tester, ManagementShell.button('Change the stock'));
      expect(inDialog('20'), findsOneWidget);
      expect(inDialog('15'), findsOneWidget);
      await ManagementShell.agree(tester);

      expect(bodyOf(shell.sent('POST /own-products/700/stock').single),
          <String, Object?>{'stock': 15, 'seen': 20, 'reason': 'damage'});
    });

    testWidgets('below what is held for orders cannot be sent',
        (WidgetTester tester) async {
      await openFigures(tester);
      await ManagementShell.type(tester, 'New stock', '3');
      await ManagementShell.settle(tester);
      await chooseReason(tester, 'Damaged');

      expect(
          find.text('The stock cannot be lower than what is held for orders.'),
          findsOneWidget);
      expect(canPress(tester, 'Change the stock'), isFalse);

      await ManagementShell.type(tester, 'New stock', '4');
      await ManagementShell.settle(tester);
      expect(canPress(tester, 'Change the stock'), isTrue);
    });

    testWidgets('that an order took meanwhile is refused with its reason',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('POST /own-products/700/stock', <ServerAnswer>[
        ManagementShell.management('error_stock_is_below_what_is_held'),
        ManagementShell.management('error_product_stock_changed'),
      ]);
      await openFigures(tester, shell: shell);
      await ManagementShell.type(tester, 'New stock', '5');
      await ManagementShell.settle(tester);
      await chooseReason(tester, 'Damaged');

      await ManagementShell.press(
          tester, ManagementShell.button('Change the stock'));
      await ManagementShell.agree(tester);
      expect(
          find.text('The stock cannot be lower than what is held for orders.'),
          findsOneWidget);

      await ManagementShell.press(
          tester, ManagementShell.button('Change the stock'));
      await ManagementShell.agree(tester);
      expect(find.text('The stock changed after you opened this page'),
          findsOneWidget);
      expect(find.text('Saved'), findsNothing);
    });

    testWidgets('that could not be recorded says that nothing changed',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('POST /own-products/700/stock', <ServerAnswer>[
        (
          status: 409,
          body: <String, Object?>{
            'errors': <Object?>[
              <String, Object?>{
                'code': 'not_possible',
                'reason': 'stock_change_could_not_be_written_down'
              }
            ]
          }
        ),
      ]);
      await openFigures(tester, shell: shell);
      await ManagementShell.type(tester, 'New stock', '5');
      await ManagementShell.settle(tester);
      await chooseReason(tester, 'Damaged');

      await ManagementShell.press(
          tester, ManagementShell.button('Change the stock'));
      await ManagementShell.agree(tester);
      expect(
          find.text(
              'The stock did not change because the movement could not be recorded. Try again.'),
          findsOneWidget);
      expect(find.text('Saved'), findsNothing);
    });

    testWidgets('kept by a warehouse says so in place of the button',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('GET /own-products/700/figures', <ServerAnswer>[
        changed(
            'own_product_figures',
            (Map<String, dynamic> data) => data['stock_is_not_set_here'] =
                'stock_is_set_by_the_warehouse_sync')
      ]);
      await openFigures(tester, shell: shell);

      expect(
          find.text(
              'The stock of this product comes from its warehouse and is changed there.'),
          findsOneWidget);
      expect(ManagementShell.button('Change the stock'), findsNothing);
    });

    testWidgets('of a choice of the product is changed for that choice alone',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('GET /own-products/700/figures', <ServerAnswer>[
        changed(
            'own_product_figures',
            (Map<String, dynamic> data) => data['variants'] = <Object?>[
                  <String, Object?>{
                    'key': 'Red',
                    'price': '5.000',
                    'stock': 12,
                    'held': 1
                  },
                  <String, Object?>{
                    'key': 'Pink',
                    'price': '5.500',
                    'stock': 8,
                    'held': 3
                  },
                ])
      ]);
      await openFigures(tester, shell: shell);
      await ManagementShell.press(tester, find.text('Pink').last);
      await ManagementShell.type(tester, 'New stock', '9');
      await ManagementShell.settle(tester);
      await chooseReason(tester, 'Found');
      await ManagementShell.press(
          tester, ManagementShell.button('Change the stock'));
      await ManagementShell.agree(tester);

      expect(
          bodyOf(shell.sent('POST /own-products/700/stock').single),
          <String, Object?>{
            'stock': 9,
            'seen': 8,
            'reason': 'found',
            'variant': 'Pink'
          });
    });
  });

  testWidgets(
      'the code, the category and the unit of a product are changed after what changes is shown',
      (WidgetTester tester) async {
    final ManagementShell shell = await openProduct(tester);
    await ManagementShell.press(
        tester, ManagementShell.button('Code, category and unit'));
    await tester.enterText(
        find.widgetWithText(TextField, 'ROSE700'), 'ROSE701');
    await ManagementShell.settle(tester);
    await ManagementShell.press(tester, ManagementShell.button('Save'));

    expect(inDialog('ROSE700'), findsOneWidget);
    expect(inDialog('ROSE701'), findsOneWidget);
    await ManagementShell.agree(tester);
    expect(bodyOf(shell.sent('POST /own-products/700/details').single)['code'],
        'ROSE701');
  });

  group('an offer', () {
    Future<ManagementShell> openOffer(WidgetTester tester,
        {ManagementShell? shell}) async {
      final ManagementShell opened =
          await openPart(tester, Icons.bolt_outlined, shell: shell);
      await ManagementShell.press(
          tester, ManagementShell.button('Open the offer'));
      return opened;
    }

    testWidgets('is switched on with the stamp it was read with',
        (WidgetTester tester) async {
      final ManagementShell shell = await openOffer(tester);
      await ManagementShell.press(tester, ManagementShell.button('Switch on'));
      expect(inDialog('Off'), findsOneWidget);
      expect(inDialog('On'), findsOneWidget);
      expect(shell.writes, isEmpty);
      await ManagementShell.agree(tester);

      final RecordedRequest sent = shell.sent('POST /offers/90/state').single;
      expect(sent.uri.queryParameters, <String, String>{'market': 'KW'});
      expect(bodyOf(sent), <String, Object?>{
        'stamp': 'the-stamp-it-has-now',
        'state': 'active'
      });
    });

    testWidgets('says that it took the place of the one that was on',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('POST /offers/90/state', <ServerAnswer>[
        changed('offer', (Map<String, dynamic> data) {
          data['state'] = 'active';
          data['stood_down'] = <int>[88];
        })
      ]);
      shell.answer('GET /offers/90', <ServerAnswer>[
        ManagementShell.management('offer'),
        changed(
            'offer', (Map<String, dynamic> data) => data['state'] = 'active'),
      ]);
      await openOffer(tester, shell: shell);
      await ManagementShell.press(tester, ManagementShell.button('Switch on'));
      await ManagementShell.agree(tester);

      expect(
          find.text('The offer of this kind that was on is switched off now.'),
          findsOneWidget);
      expect(ManagementShell.button('Switch off'), findsOneWidget);
    });

    testWidgets('gives a product up, and takes one that was looked for',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('GET /offers/90', <ServerAnswer>[
        changed(
            'offer',
            (Map<String, dynamic> data) => data['found'] = <Object?>[
                  <String, Object?>{
                    'id': 701,
                    'name': 'Lip balm',
                    'code': 'LIP701',
                    'is_own': false,
                    'picture': null
                  },
                ])
      ]);
      await openOffer(tester, shell: shell);
      await tester.enterText(find.byType(TextField).last, 'Lip');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await ManagementShell.settle(tester);
      expect(shell.sent('GET /offers/90').last.uri.queryParameters['search'],
          'Lip');
      expect(find.text("A shop's product"), findsOneWidget);

      await ManagementShell.press(
          tester, find.byIcon(Icons.add_circle_outline_rounded));
      await ManagementShell.agree(tester);
      await ManagementShell.press(
          tester, find.byIcon(Icons.remove_circle_outline_rounded));
      await ManagementShell.agree(tester);
      expect(
          shell.sent('POST /offers/90/products').map(bodyOf).toList(),
          <Map<String, Object?>>[
            <String, Object?>{
              'add': <int>[701]
            },
            <String, Object?>{
              'remove': <int>[700]
            },
          ]);
    });

    testWidgets('is prepared switched off, with its picture and its words',
        (WidgetTester tester) async {
      final ManagementShell shell = await openPart(tester, Icons.bolt_outlined,
          shell: await ManagementShell.signIn(chosen: ManagementShell.picture));
      await ManagementShell.press(tester, ManagementShell.button('New offer'));
      await ManagementShell.type(tester, 'Name · English', 'Eid offer');
      await ManagementShell.settle(tester);
      expect(canPress(tester, 'Save as a draft'), isFalse,
          reason: 'a flash deal has a picture');
      await ManagementShell.press(
          tester, ManagementShell.button('Choose a picture'));
      await ManagementShell.press(
          tester, ManagementShell.button('Save as a draft'));
      await ManagementShell.agree(tester);

      final RecordedRequest sent = shell.sent('POST /offers').single;
      expect(formOf(sent)['kind'], 'flash_deal');
      expect(formOf(sent)['words[en]'], 'Eid offer');
      expect((sent.data! as FormData).files.single.key, 'picture');
    });

    testWidgets('that also runs elsewhere is only read',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('GET /offers/90', <ServerAnswer>[
        changed(
            'offer', (Map<String, dynamic> data) => data['may_change'] = false)
      ]);
      await openOffer(tester, shell: shell);

      expect(find.textContaining('also runs in a market outside your grant'),
          findsOneWidget);
      expect(ManagementShell.button('Switch on'), findsNothing);
      expect(ManagementShell.button('Edit'), findsNothing);
      expect(find.byIcon(Icons.remove_circle_outline_rounded), findsNothing);
    });

    testWidgets('offers each act to the grant that holds it',
        (WidgetTester tester) async {
      await openOffer(tester,
          shell: await ManagementShell.signIn(without: <PlatformCapability>{
            PlatformCapability.offerSwitch,
            PlatformCapability.offerProducts
          }));

      expect(ManagementShell.button('Switch on'), findsNothing);
      expect(find.byIcon(Icons.remove_circle_outline_rounded), findsNothing);
      expect(ManagementShell.button('Edit'), findsOneWidget);
    });
  });

  group('a coupon', () {
    testWidgets('is switched on, and one somebody changed is read again',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('POST /coupons/81/state',
          <ServerAnswer>[ManagementShell.management('error_coupon_changed')]);
      await openPart(tester, Icons.confirmation_number_outlined, shell: shell);
      await ManagementShell.press(tester, ManagementShell.button('Switch on'));
      await ManagementShell.agree(tester);

      expect(
          bodyOf(shell.sent('POST /coupons/81/state').single),
          <String, Object?>{
            'stamp': 'the-stamp-it-has-now',
            'state': 'active'
          });
      expect(find.text('Somebody else changed this coupon'), findsOneWidget);
      expect(find.text('Saved'), findsNothing);

      await ManagementShell.press(
          tester, ManagementShell.button('Read it again'));
      expect(shell.sent('GET /coupons'), hasLength(2));
      expect(find.text('Somebody else changed this coupon'), findsNothing);
    });

    testWidgets('is edited with what it holds, and its change is shown first',
        (WidgetTester tester) async {
      final ManagementShell shell =
          await openPart(tester, Icons.confirmation_number_outlined);
      await ManagementShell.press(tester, ManagementShell.button('Edit'));
      expect(canPress(tester, 'Save'), isFalse);
      await tester.enterText(
          find.widgetWithText(TextField, 'Spring'), 'Spring days');
      await ManagementShell.settle(tester);
      await ManagementShell.press(tester, ManagementShell.button('Save'));
      expect(inDialog('Spring'), findsOneWidget);
      expect(inDialog('Spring days'), findsOneWidget);
      await ManagementShell.agree(tester);

      final Map<Object?, Object?> sent =
          bodyOf(shell.sent('POST /coupons/81').single);
      expect(sent['title'], 'Spring days');
      expect(sent['code'], 'SPRING10');
      expect(sent['stamp'], 'the-stamp-it-has-now');
      expect(sent['start_date'], '2026-11-17');
    });

    testWidgets('of a shop is switched and not edited',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('GET /coupons', <ServerAnswer>[
        (
          status: 200,
          body: <String, Object?>{
            ...ManagementShell.management('coupons').body!
                as Map<String, dynamic>,
            'data': <Object?>[
              <String, Object?>{
                ...ManagementShell.couponOfTheList(),
                'may_change': false
              }
            ],
          }
        )
      ]);
      await openPart(tester, Icons.confirmation_number_outlined, shell: shell);

      expect(ManagementShell.button('Edit'), findsNothing);
      expect(ManagementShell.button('Switch on'), findsOneWidget);
      expect(find.textContaining('for a certain shop or customer'),
          findsOneWidget);
    });

    testWidgets('is not switched by a grant that cannot',
        (WidgetTester tester) async {
      await openPart(tester, Icons.confirmation_number_outlined,
          shell: await ManagementShell.signIn(
              without: <PlatformCapability>{PlatformCapability.couponSwitch}));

      expect(find.text('Spring'), findsOneWidget);
      expect(ManagementShell.button('Switch on'), findsNothing);
    });
  });

  group('a set of products', () {
    testWidgets('names a category by its name, and leaves a figure as it is',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      final Map<String, dynamic> body = Map<String, dynamic>.from(
          ManagementShell.management('product_sets').body! as Map);
      shell.answer('GET /product-sets', <ServerAnswer>[
        (
          status: 200,
          body: <String, Object?>{
            ...body,
            'data': <Object?>[
              <String, Object?>{
                ...(body['data'] as List<dynamic>).first
                    as Map<String, dynamic>,
                'rules': <Object?>[
                  <String, Object?>{
                    'field': 'stock',
                    'operator': 'greater_than',
                    'value': 5
                  },
                  <String, Object?>{
                    'field': 'category',
                    'operator': 'in',
                    'value': <Object?>[5]
                  },
                ]
              }
            ]
          }
        )
      ]);
      await openPart(tester, Icons.collections_bookmark_outlined, shell: shell);

      expect(find.textContaining('more than 5'), findsOneWidget);
      expect(find.textContaining('Serums'), findsOneWidget);
    });

    testWidgets('is only read by an operator of some of the markets',
        (WidgetTester tester) async {
      await openPart(tester, Icons.collections_bookmark_outlined);
      expect(find.text('Price: more than 1'), findsOneWidget);
      await ManagementShell.press(
          tester, ManagementShell.button('Open the set'));

      expect(find.textContaining('belongs to every market'), findsOneWidget);
      expect(ManagementShell.button('Switch on'), findsNothing);
      expect(ManagementShell.button('Edit'), findsNothing);
    });

    testWidgets('is changed with a rule more, and the change is shown first',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('GET /product-sets/95', <ServerAnswer>[
        changed('product_set',
            (Map<String, dynamic> data) => data['may_change'] = true)
      ]);
      await openPart(tester, Icons.collections_bookmark_outlined, shell: shell);
      await ManagementShell.press(
          tester, ManagementShell.button('Open the set'));
      await ManagementShell.press(tester, ManagementShell.button('Edit'));
      expect(canPress(tester, 'Save'), isFalse);
      await tester.enterText(find.widgetWithText(TextField, '1'), '3');
      await ManagementShell.settle(tester);
      await ManagementShell.press(tester, ManagementShell.button('Save'));
      expect(inDialog('Price: more than 1'), findsOneWidget);
      expect(inDialog('Price: more than 3'), findsOneWidget);
      await ManagementShell.agree(tester);

      expect(
          bodyOf(shell.sent('POST /product-sets/95').single), <String, Object?>{
        'stamp': 'the-stamp-it-has-now',
        'name': 'Gentle care',
        'rules': <Map<String, Object?>>[
          <String, Object?>{
            'field': 'price',
            'operator': 'greater_than',
            'value': 3
          }
        ],
        'sort_by': 'newest',
      });
    });
  });
}
