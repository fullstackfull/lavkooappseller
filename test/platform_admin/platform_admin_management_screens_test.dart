import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_step_up_dialog.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_choice_chips.dart';

import 'support/management_shell.dart';
import 'support/scripted_adapter.dart';

/// The daily management of the platform from the phone (F-036), through the real layers of the app, against the answers
/// of the backend's own contract files.
void main() {
  Future<ManagementShell> openPart(WidgetTester tester, IconData icon,
      {ManagementShell? shell}) async {
    final ManagementShell opened = shell ?? await ManagementShell.signIn();
    await opened.pump(tester);
    await ManagementShell.open(tester, icon);
    return opened;
  }

  Map<Object?, Object?> bodyOf(RecordedRequest request) =>
      request.data! as Map<Object?, Object?>;
  Map<String, String> formOf(RecordedRequest request) =>
      Map<String, String>.fromEntries((request.data! as FormData).fields);

  group('the platform\'s own products', () {
    testWidgets(
        'are listed for the market in view, without a price and without a stock',
        (WidgetTester tester) async {
      final ManagementShell shell =
          await openPart(tester, Icons.shopping_bag_outlined);

      expect(find.text('Rose serum'), findsOneWidget);
      expect(find.text('ROSE700'), findsOneWidget);
      expect(
          shell.sent('GET /own-products').single.uri.queryParameters['market'],
          'KW');
      expect(find.textContaining('KWD'), findsNothing);
    });

    testWidgets('are asked for one market at a time',
        (WidgetTester tester) async {
      final ManagementShell shell =
          await ManagementShell.signIn(market: PlatformMarketCode.all);
      await openPart(tester, Icons.shopping_bag_outlined, shell: shell);

      expect(
          find.text("Choose one market to see the platform's products in it."),
          findsOneWidget);
      expect(shell.sent('GET /own-products'), isEmpty);

      await ManagementShell.press(tester, find.text('Kuwait'));
      expect(find.text('Rose serum'), findsOneWidget);
    });

    testWidgets('of one market are never shown under the name of another',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('GET /own-products', <ServerAnswer>[
        ManagementShell.management('own_products'),
        ManagementShell.offline
      ]);
      await openPart(tester, Icons.shopping_bag_outlined, shell: shell);
      expect(find.text('Rose serum'), findsOneWidget);

      await ManagementShell.press(tester, find.text('Saudi Arabia'));
      expect(shell.sent('GET /own-products').last.uri.queryParameters['market'],
          'SA');
      expect(find.text('Rose serum'), findsNothing);
      expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
    });

    testWidgets(
        'an answer that comes after the market was changed is thrown away',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('GET /own-products', <ServerAnswer>[
        ManagementShell.management('own_products'),
        ManagementShell.offline
      ]);
      final Completer<void> late = shell.holdBack('GET /own-products');
      await openPart(tester, Icons.shopping_bag_outlined, shell: shell);
      await ManagementShell.press(tester, find.text('Saudi Arabia'));

      late.complete();
      await ManagementShell.settle(tester);
      expect(find.text('Rose serum'), findsNothing);
    });

    testWidgets('are searched and narrowed by the server',
        (WidgetTester tester) async {
      final ManagementShell shell =
          await openPart(tester, Icons.shopping_bag_outlined);

      await tester.enterText(find.byType(TextField).first, 'rose');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await ManagementShell.settle(tester);
      expect(shell.sent('GET /own-products').last.uri.queryParameters['search'],
          'rose');

      await ManagementShell.press(
          tester,
          find.descendant(
              of: find.byType(PlatformChipRow<String?>),
              matching: find.text('Hidden')));
      expect(shell.sent('GET /own-products').last.uri.queryParameters['state'],
          'hidden');
    });

    testWidgets('are shown to customers only after the question is agreed to',
        (WidgetTester tester) async {
      final ManagementShell shell =
          await openPart(tester, Icons.shopping_bag_outlined);
      await ManagementShell.press(tester, find.text('Rose serum'));
      await ManagementShell.press(
          tester, ManagementShell.button('Show in the shop'));

      expect(shell.writes, isEmpty);
      await ManagementShell.press(
          tester,
          find.descendant(
              of: find.byType(Dialog), matching: find.text('Cancel')));
      expect(shell.writes, isEmpty,
          reason: 'a question that was turned down writes nothing');

      await ManagementShell.press(
          tester, ManagementShell.button('Show in the shop'));
      await ManagementShell.agree(tester);
      expect(bodyOf(shell.sent('POST /own-products/700/visibility').single),
          <String, Object?>{'state': 'visible'});
    });

    testWidgets(
        'a write that wants the second factor asks for it and is sent once more',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.refuseOnce(
          'POST /own-products/700/visibility', ManagementShell.stepUpRequired);
      await openPart(tester, Icons.shopping_bag_outlined, shell: shell);
      await ManagementShell.press(tester, find.text('Rose serum'));
      await ManagementShell.press(
          tester, ManagementShell.button('Show in the shop'));
      await ManagementShell.agree(tester);

      expect(find.byType(PlatformAdminStepUpDialog), findsOneWidget);
      expect(shell.sent('POST /own-products/700/visibility'), hasLength(1));

      await tester.enterText(
          find.descendant(
              of: find.byType(PlatformAdminStepUpDialog),
              matching: find.byType(TextField)),
          '123456');
      await tester.pump();
      await ManagementShell.press(
          tester,
          find
              .descendant(
                  of: find.byType(PlatformAdminStepUpDialog),
                  matching: find.byWidgetPredicate(
                      (Widget widget) => widget is ButtonStyleButton))
              .last);

      expect(shell.sent('POST /auth/step-up'), hasLength(1));
      expect(shell.sent('POST /own-products/700/visibility'), hasLength(2));
      expect(find.byType(PlatformAdminStepUpDialog), findsNothing);
    });

    testWidgets('and is not sent again when the second factor is not given',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('POST /own-products/700/visibility',
          <ServerAnswer>[ManagementShell.stepUpRequired]);
      await openPart(tester, Icons.shopping_bag_outlined, shell: shell);
      await ManagementShell.press(tester, find.text('Rose serum'));
      await ManagementShell.press(
          tester, ManagementShell.button('Show in the shop'));
      await ManagementShell.agree(tester);
      await ManagementShell.press(
          tester,
          find.descendant(
              of: find.byType(PlatformAdminStepUpDialog),
              matching: find.text('Cancel')));

      expect(shell.sent('POST /own-products/700/visibility'), hasLength(1));
    });

    testWidgets(
        'have their words written in one language, and typed words are not lost by accident',
        (WidgetTester tester) async {
      final ManagementShell shell =
          await openPart(tester, Icons.shopping_bag_outlined);
      await ManagementShell.press(tester, find.text('Rose serum'));
      expect(
          tester
              .widget<ButtonStyleButton>(
                  ManagementShell.button('Save the words'))
              .onPressed,
          isNull,
          reason: 'there is nothing to save yet');

      await ManagementShell.type(tester, 'Name', 'Rose night serum');
      await ManagementShell.press(tester, find.byTooltip('Back').last);
      expect(find.text('Leave without saving?'), findsOneWidget);
      await ManagementShell.press(
          tester,
          find.descendant(
              of: find.byType(Dialog), matching: find.text('Cancel')));
      expect(find.text('Rose night serum'), findsOneWidget);

      await ManagementShell.press(
          tester, ManagementShell.button('Save the words'));
      await ManagementShell.agree(tester);
      expect(
          bodyOf(shell.sent('POST /own-products/700/words').single),
          <String, Object?>{
            'locale': 'en',
            'name': 'Rose night serum',
            'description': 'Made of roses'
          });
    });

    testWidgets(
        'a product with no price is not offered to customers, and the reason is said',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      final Map<String, dynamic> body = Map<String, dynamic>.from(
          ManagementShell.management('own_product').body! as Map);
      shell.answer('GET /own-products/700', <ServerAnswer>[
        (
          status: 200,
          body: <String, Object?>{
            'data': <String, Object?>{
              ...body['data'] as Map,
              'has_price': false
            }
          }
        )
      ]);
      await openPart(tester, Icons.shopping_bag_outlined, shell: shell);
      await ManagementShell.press(tester, find.text('Rose serum'));

      expect(find.text('Set a price before this product can be shown.'),
          findsOneWidget);
      expect(ManagementShell.button('Show in the shop'), findsNothing);
    });

    testWidgets('get a picture of the phone', (WidgetTester tester) async {
      final ManagementShell shell =
          await ManagementShell.signIn(chosen: ManagementShell.picture);
      await openPart(tester, Icons.shopping_bag_outlined, shell: shell);
      await ManagementShell.press(tester, find.text('Rose serum'));
      expect(find.textContaining('Best size:'), findsOneWidget);
      await ManagementShell.press(
          tester, ManagementShell.button('Add a picture'));
      await ManagementShell.agree(tester);

      final RecordedRequest sent =
          shell.sent('POST /own-products/700/pictures').single;
      expect(formOf(sent)['place'], 'gallery');
      expect((sent.data! as FormData).files.single.key, 'picture');
    });

    testWidgets(
        'a new one is a draft of the market, with its words, its code, its category and its picture',
        (WidgetTester tester) async {
      final ManagementShell shell =
          await ManagementShell.signIn(chosen: ManagementShell.picture);
      await openPart(tester, Icons.shopping_bag_outlined, shell: shell);
      await ManagementShell.press(
          tester, ManagementShell.button('New product'));

      Finder save() => ManagementShell.button('Save as a draft');
      expect(tester.widget<ButtonStyleButton>(save()).onPressed, isNull);

      await ManagementShell.press(
          tester, ManagementShell.button('Choose a picture'));
      await ManagementShell.type(tester, 'Name (English)', 'Amber mist');
      await ManagementShell.type(tester, 'Product code', 'AMBER1');
      await ManagementShell.press(tester, find.text('Select category'));
      await ManagementShell.press(tester, find.text('Serums'));
      await ManagementShell.press(tester, save());
      await ManagementShell.agree(tester);

      final RecordedRequest sent = shell.sent('POST /own-products').single;
      expect(sent.uri.queryParameters, <String, String>{'market': 'KW'});
      expect(formOf(sent), <String, String>{
        'words[en][name]': 'Amber mist',
        'code': 'AMBER1',
        'category_id': '5'
      });
      expect(find.text('Rose serum'), findsOneWidget,
          reason: 'the list is back, and read again');
    });

    testWidgets('offer no act the grant does not hold',
        (WidgetTester tester) async {
      final ManagementShell shell =
          await ManagementShell.signIn(without: <PlatformCapability>{
        PlatformCapability.productDrafts,
        PlatformCapability.productWords,
        PlatformCapability.productPictures,
        PlatformCapability.productVisibility,
      });
      await openPart(tester, Icons.shopping_bag_outlined, shell: shell);
      expect(ManagementShell.button('New product'), findsNothing);

      await ManagementShell.press(tester, find.text('Rose serum'));
      for (final String act in <String>[
        'Show in the shop',
        'Save the words',
        'Add a picture',
        'Change the main picture'
      ]) {
        expect(ManagementShell.button(act), findsNothing, reason: act);
      }
    });
  });

  group('the banners', () {
    testWidgets('are shown and hidden in their own market',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('POST /banners/70/visibility', <ServerAnswer>[
        (
          status: 200,
          body: <String, Object?>{
            'data': <String, Object?>{'id': 70, 'state': 'shown'}
          }
        )
      ]);
      await openPart(tester, Icons.view_carousel_outlined, shell: shell);
      expect(find.text('Banner 70'), findsOneWidget);

      await ManagementShell.press(
          tester, ManagementShell.button('Show the banner'));
      await ManagementShell.agree(tester);

      final RecordedRequest sent =
          shell.sent('POST /banners/70/visibility').single;
      expect(sent.uri.queryParameters['market'], 'KW');
      expect(bodyOf(sent), <String, Object?>{'state': 'shown'});
      expect(shell.sent('GET /banners'), hasLength(2),
          reason: 'the list is read again');
    });

    testWidgets('one that also runs in another market is read and not changed',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      final Map<String, dynamic> body = Map<String, dynamic>.from(
          ManagementShell.management('banners').body! as Map);
      shell.answer('GET /banners', <ServerAnswer>[
        (
          status: 200,
          body: <String, Object?>{
            'data': <Object?>[
              <String, Object?>{
                ...(body['data'] as List).first as Map,
                'may_change': false
              }
            ],
            'meta': body['meta'],
          }
        )
      ]);
      await openPart(tester, Icons.view_carousel_outlined, shell: shell);

      expect(
          find.text(
              'This banner also runs in another market. Change it at the panel.'),
          findsOneWidget);
      expect(ManagementShell.button('Show the banner'), findsNothing);
      expect(ManagementShell.button('Edit the words'), findsNothing);
      expect(ManagementShell.button('Change the picture'), findsNothing);
    });

    testWidgets(
        'a new one is made hidden, and a field the server refuses is marked',
        (WidgetTester tester) async {
      final ManagementShell shell =
          await ManagementShell.signIn(chosen: ManagementShell.picture);
      shell.answer('POST /banners', <ServerAnswer>[
        (
          status: 422,
          body: <String, Object?>{
            'errors': <Object?>[
              <String, Object?>{
                'code': 'invalid_body',
                'message': 'no',
                'fields': <String, Object?>{
                  'url': <String>['The url field must be a valid URL.']
                },
              }
            ]
          }
        )
      ]);
      await openPart(tester, Icons.view_carousel_outlined, shell: shell);
      await ManagementShell.press(tester, ManagementShell.button('New banner'));
      await ManagementShell.press(tester, find.text('Where it stands *'));
      await ManagementShell.press(tester, find.text('Footer banner'));
      await ManagementShell.press(
          tester, ManagementShell.button('Choose a picture'));
      await ManagementShell.type(tester, 'Where it leads', 'lavkoo');
      await ManagementShell.press(
          tester, ManagementShell.button('Save as a draft'));
      await ManagementShell.agree(tester);

      expect(formOf(shell.sent('POST /banners').single),
          containsPair('place', 'Footer Banner'));
      expect(find.text('Some fields were not accepted.'), findsOneWidget);
      expect(find.text('Check this field'), findsOneWidget);
      expect(find.text('The url field must be a valid URL.'), findsNothing,
          reason: 'the words of the server are for a log');
      expect(find.text('lavkoo'), findsOneWidget,
          reason: 'what was typed is still there to be put right');
    });

    testWidgets(
        'are given another picture, after a question, with a fresh second factor and the size that fits',
        (WidgetTester tester) async {
      final ManagementShell shell =
          await ManagementShell.signIn(chosen: ManagementShell.picture);
      shell.answer('POST /banners/70/picture', <ServerAnswer>[
        ManagementShell.stepUpRequired,
        (
          status: 200,
          body: <String, Object?>{
            'data': <String, Object?>{'id': 70, 'state': 'hidden'}
          }
        )
      ]);
      await openPart(tester, Icons.view_carousel_outlined, shell: shell);
      await ManagementShell.press(
          tester, ManagementShell.button('Change the picture'));

      expect(find.textContaining('Best size:'), findsNWidgets(2),
          reason: 'one for each of its two pictures');
      expect(
          find.text('Phones are shown the picture above now.'), findsOneWidget);
      expect(
          tester
              .widget<ButtonStyleButton>(
                  ManagementShell.button('Save the picture'))
              .onPressed,
          isNull,
          reason: 'there is nothing to save yet');

      await ManagementShell.press(
          tester, ManagementShell.button('Choose a picture'));
      await ManagementShell.press(
          tester, ManagementShell.button('Save the picture'));
      expect(shell.writes, isEmpty);
      await ManagementShell.agree(tester);
      final Finder again = find.byType(PlatformAdminStepUpDialog);
      await tester.enterText(
          find.descendant(of: again, matching: find.byType(TextField)),
          '123456');
      await tester.pump();
      await ManagementShell.press(
          tester,
          find
              .descendant(
                  of: again,
                  matching: find.byWidgetPredicate(
                      (Widget widget) => widget is ButtonStyleButton))
              .last);

      final RecordedRequest sent = shell.sent('POST /banners/70/picture').last;
      expect(shell.sent('POST /banners/70/picture'), hasLength(2),
          reason: 'the same act is sent again once the factor is proved');
      expect(sent.uri.queryParameters['market'], 'KW');
      expect(
          (sent.data! as FormData)
              .files
              .map((MapEntry<String, MultipartFile> file) => file.key),
          <String>['mobile_picture'],
          reason: 'the picture that was not touched is not sent');
      expect(find.text('Banner 70'), findsOneWidget);
    });

    testWidgets('offer no act the grant does not hold',
        (WidgetTester tester) async {
      final ManagementShell shell =
          await ManagementShell.signIn(without: <PlatformCapability>{
        PlatformCapability.bannerDrafts,
        PlatformCapability.bannerWords,
        PlatformCapability.bannerPictures,
        PlatformCapability.bannerVisibility,
      });
      await openPart(tester, Icons.view_carousel_outlined, shell: shell);

      expect(find.text('Banner 70'), findsOneWidget);
      for (final String act in <String>[
        'New banner',
        'Edit the words',
        'Change the picture',
        'Show the banner'
      ]) {
        expect(ManagementShell.button(act), findsNothing, reason: act);
      }
    });
  });

  group('the drafts of what is offered to customers', () {
    testWidgets(
        'the back button of the phone closes the form and stays in the part it was opened from',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      await openPart(tester, Icons.local_offer_outlined, shell: shell);
      await ManagementShell.press(
          tester, ManagementShell.button('New coupon draft'));
      expect(ManagementShell.button('Save as a draft'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await ManagementShell.settle(tester);
      expect(ManagementShell.button('New coupon draft'), findsOneWidget);
    });

    testWidgets(
        'a coupon is written down switched off, its figures as they were typed',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('POST /coupon-drafts', <ServerAnswer>[
        (
          status: 200,
          body: <String, Object?>{
            'data': <String, Object?>{'id': 2, 'state': 'draft'}
          }
        )
      ]);
      await openPart(tester, Icons.local_offer_outlined, shell: shell);
      expect(
          find.text(
              'Nobody can use a coupon in this list until it is switched on.'),
          findsOneWidget);

      await ManagementShell.press(
          tester, ManagementShell.button('New coupon draft'));
      await ManagementShell.type(tester, 'Name of the coupon', 'Eid');
      await ManagementShell.type(tester, 'Coupon code', 'EID10');
      await ManagementShell.type(tester, 'Discount', '10');
      await ManagementShell.type(tester, 'Smallest purchase', '5.250');
      expect(
          tester
              .widget<ButtonStyleButton>(
                  ManagementShell.button('Save as a draft'))
              .onPressed,
          isNull,
          reason: 'a percentage has a most it can take off');
      await ManagementShell.type(tester, 'Maximum discount', '3.500');
      await ManagementShell.press(
          tester, ManagementShell.button('Save as a draft'));
      await ManagementShell.agree(tester);

      final RecordedRequest sent = shell.sent('POST /coupon-drafts').single;
      expect(sent.uri.queryParameters['market'], 'KW');
      expect(bodyOf(sent), containsPair('min_purchase', '5.250'));
      expect(bodyOf(sent), containsPair('max_discount', '3.500'));
      expect(bodyOf(sent), containsPair('discount_type', 'percentage'));
      expect(bodyOf(sent).keys, isNot(contains('status')),
          reason: 'a draft is never asked to be switched on');
    });

    testWidgets('a campaign is written down for a page the server names',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('POST /campaign-drafts', <ServerAnswer>[
        (
          status: 200,
          body: <String, Object?>{
            'data': <String, Object?>{'id': 2, 'state': 'draft', 'page': 'home'}
          }
        )
      ]);
      await openPart(tester, Icons.campaign_outlined, shell: shell);
      expect(find.text('Spring'), findsOneWidget);

      await ManagementShell.press(
          tester, ManagementShell.button('New campaign draft'));
      await ManagementShell.type(tester, 'Name of the campaign', 'Eid');
      await ManagementShell.press(
          tester, ManagementShell.button('Save as a draft'));
      await ManagementShell.agree(tester);

      final Map<Object?, Object?> body =
          bodyOf(shell.sent('POST /campaign-drafts').single);
      expect(body, containsPair('name', 'Eid'));
      expect(body, containsPair('page', 'home'));
      expect(body['starts_at'], matches(RegExp(r'^\d{4}-\d{2}-\d{2}$')));
      expect(body['ends_at'], endsWith(' 23:59:59'),
          reason: 'the last day that is chosen is a whole day');
    });

    testWidgets('an installation without campaigns says so',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('GET /campaign-drafts', <ServerAnswer>[
        (
          status: 409,
          body: <String, Object?>{
            'errors': <Object?>[
              <String, Object?>{
                'code': 'not_possible',
                'reason': 'campaigns_are_not_installed'
              }
            ]
          }
        )
      ]);
      await openPart(tester, Icons.campaign_outlined, shell: shell);

      expect(find.text('Campaigns are not set up on this installation.'),
          findsOneWidget);
      expect(ManagementShell.button('New campaign draft'), findsNothing);
    });
  });

  testWidgets(
      'what a market still needs is read, and nothing on it opens the market',
      (WidgetTester tester) async {
    final ManagementShell shell =
        await openPart(tester, Icons.checklist_rounded);

    expect(find.text('Still missing before this market can open: 3'),
        findsOneWidget);
    expect(find.text('Tax settings'), findsOneWidget);
    expect(find.text('Missing'), findsNWidgets(3));
    expect(find.text('Ready'), findsNWidgets(6));
    expect(shell.writes, isEmpty);
  });

  group('an order', () {
    testWidgets(
        'is moved to a step the server names, from the status it was read in',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('POST /orders/7000/step', <ServerAnswer>[
        (
          status: 200,
          body: <String, Object?>{
            'data': <String, Object?>{
              'id': 7000,
              'market': 'KW',
              'status': 'confirmed',
              'next': <String>[]
            }
          }
        )
      ]);
      await shell.pump(tester);
      await ManagementShell.press(
          tester, find.byIcon(Icons.receipt_long_outlined));
      expect(ManagementShell.button('Move to the next step'), findsOneWidget,
          reason:
              'one order waits, and one was delivered and has no step left');

      await ManagementShell.press(
          tester, ManagementShell.button('Move to the next step'));
      final Finder sheet = find.byType(BottomSheet);
      expect(find.descendant(of: sheet, matching: find.byType(TextButton)),
          findsNWidgets(2));
      expect(
          find.descendant(
              of: sheet, matching: find.byType(LavkooBusyButtonWidget)),
          findsOneWidget,
          reason:
              'the first step that comes is the main button, two others stand under it');
      for (final String forbidden in <String>[
        'Delivered',
        'Canceled',
        'Returned',
        'Failed'
      ]) {
        expect(
            find.descendant(
                of: find.descendant(
                    of: sheet,
                    matching: find.byWidgetPredicate(
                        (Widget widget) => widget is ButtonStyleButton)),
                matching: find.text(forbidden)),
            findsNothing,
            reason: 'the road names where it ends, no button goes there');
      }

      await ManagementShell.press(
          tester, find.widgetWithText(LavkooBusyButtonWidget, 'Confirmed'));
      expect(shell.writes, isEmpty);
      await ManagementShell.agree(tester);

      expect(bodyOf(shell.sent('POST /orders/7000/step').single),
          <String, Object?>{'from': 'pending', 'to': 'confirmed'});
      expect(find.byType(BottomSheet), findsNothing);
      expect(shell.sent('GET /orders'), hasLength(2));
    });

    testWidgets('has no such button without the capability',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn(
          without: <PlatformCapability>{PlatformCapability.orderSteps});
      await shell.pump(tester);
      await ManagementShell.press(
          tester, find.byIcon(Icons.receipt_long_outlined));

      expect(find.textContaining('#7000'), findsOneWidget);
      expect(ManagementShell.button('Move to the next step'), findsNothing);
    });
  });

  group('a support issue', () {
    testWidgets('is closed once it is agreed to', (WidgetTester tester) async {
      final ManagementShell shell =
          await openPart(tester, Icons.support_agent_outlined);
      await ManagementShell.press(
          tester, ManagementShell.button('Close the issue'));
      expect(shell.writes, isEmpty);
      await ManagementShell.agree(tester);

      expect(bodyOf(shell.sent('POST /support-issues/31/status').single),
          <String, Object?>{'status': 'close'});
      expect(shell.sent('GET /support-issues'), hasLength(2));
    });

    testWidgets('says why when the panel would not let this operator',
        (WidgetTester tester) async {
      final ManagementShell shell = await ManagementShell.signIn();
      shell.answer('POST /support-issues/31/status', <ServerAnswer>[
        ManagementShell.management('error_panel_permission_missing')
      ]);
      await openPart(tester, Icons.support_agent_outlined, shell: shell);
      await ManagementShell.press(
          tester, ManagementShell.button('Close the issue'));
      await ManagementShell.agree(tester);

      expect(
          find.text(
              'Your role in the panel does not include this in this market.'),
          findsOneWidget);
    });

    testWidgets('has no such button without the capability',
        (WidgetTester tester) async {
      await openPart(tester, Icons.support_agent_outlined,
          shell: await ManagementShell.signIn(
              without: <PlatformCapability>{PlatformCapability.supportStatus}));

      expect(find.text('The parcel arrived open'), findsOneWidget);
      expect(ManagementShell.button('Close the issue'), findsNothing);
    });
  });

  group('what every part says while it has nothing to show', () {
    const Map<String, ({IconData icon, String empty})> lists =
        <String, ({IconData icon, String empty})>{
      'GET /own-products': (
        icon: Icons.shopping_bag_outlined,
        empty: 'No product of the platform matches in this market.'
      ),
      'GET /banners': (
        icon: Icons.view_carousel_outlined,
        empty: 'This market has no banners yet.'
      ),
      'GET /coupon-drafts': (
        icon: Icons.local_offer_outlined,
        empty: 'This market has no coupon drafts.'
      ),
      'GET /campaign-drafts': (
        icon: Icons.campaign_outlined,
        empty: 'This market has no campaign drafts.'
      ),
    };

    for (final MapEntry<String, ({IconData icon, String empty})> list
        in lists.entries) {
      testWidgets('${list.key}: nothing here, no signal, and the way back',
          (WidgetTester tester) async {
        final ManagementShell shell = await ManagementShell.signIn();
        shell.answer(list.key, <ServerAnswer>[
          ManagementShell.offline,
          (
            status: 200,
            body: <String, Object?>{
              'data': <Object?>[],
              'meta': <String, Object?>{
                'market': 'KW',
                'page': 1,
                'per_page': 25,
                'total': 0,
                'has_more': false
              },
            }
          ),
        ]);
        await openPart(tester, list.value.icon, shell: shell);
        expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);

        await ManagementShell.press(tester, ManagementShell.button('Retry'));
        expect(find.text(list.value.empty), findsOneWidget);
      });
    }
  });

  testWidgets(
      'the shop front is offered to the class that acts, and not to one that only watches',
      (WidgetTester tester) async {
    final ManagementShell shell = await ManagementShell.signIn(level: 1);
    await shell.pump(tester);
    await tester.tap(find.byIcon(Icons.apps_rounded));
    await ManagementShell.settle(tester);

    expect(find.text('The shop front'), findsNothing);
    expect(find.text('Before opening'), findsOneWidget,
        reason: 'it is only read, and the server lets a watcher read it');
  });
}
