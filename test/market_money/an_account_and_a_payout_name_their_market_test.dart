import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/seller_center/controllers/seller_center_controller.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/payout_account_model.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/models/payout_models.dart';
import 'package:syriacosmeticsmanger/features/seller_center/domain/services/seller_center_service_interface.dart';
import 'package:syriacosmeticsmanger/features/seller_center/screens/payouts_screen.dart';
import 'package:syriacosmeticsmanger/features/seller_center/screens/verification_screen.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/request_payout_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/seller_center/widgets/submit_document_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/payment_information_model.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/models/withdrawal_method_model.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/features/shop/domain/services/shop_service_interface.dart';
import 'package:syriacosmeticsmanger/features/shop/screens/add_payment_info_screen.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/markets_on_offer.dart';
import 'package:syriacosmeticsmanger/theme/controllers/theme_controller.dart';

import 'support/money_store.dart';

/// k:451 and e:415, the app's half: a shop of several markets says which balance it is paid from, and for which market a bank
/// account or a document is. A shop of one market, and a server that says nothing of markets, are asked nothing.
ApiResponse _answer(Map<String, dynamic> body) =>
    ApiResponse.withSuccess(Response<Map<String, dynamic>>(
        requestOptions: RequestOptions(path: '/'),
        statusCode: 200,
        data: body));

class _SellerCenterServer extends Fake implements SellerCenterServiceInterface {
  _SellerCenterServer(
      {this.payouts = const <String, dynamic>{},
      this.verification = const <String, dynamic>{}});

  final Map<String, dynamic> payouts;
  final Map<String, dynamic> verification;
  final List<Map<String, Object?>> received = <Map<String, Object?>>[];

  @override
  Future<dynamic> getPayouts({int offset = 1}) async => _answer(payouts);

  @override
  Future<dynamic> getVerification() async => _answer(verification);

  @override
  Future<dynamic> getOverview() async => _answer(<String, dynamic>{});

  @override
  Future<dynamic> requestPayout(
      {required double amount,
      String? method,
      String? payoutCurrency,
      String? account}) async {
    received.add(<String, Object?>{'amount': amount, 'account': account});

    return _answer(<String, dynamic>{'message': 'requested'});
  }

  @override
  Future<dynamic> submitVerificationDocument(
      {required String documentType,
      String? documentNumber,
      String? expiresAt,
      String? market,
      XFile? documentFile}) async {
    received.add(<String, Object?>{'type': documentType, 'market': market});

    return _answer(<String, dynamic>{'message': 'sent'});
  }
}

class _ShopServer extends Fake implements ShopServiceInterface {
  _ShopServer(this.accounts);

  final Map<String, dynamic> accounts;
  final List<Map<String, dynamic>> received = <Map<String, dynamic>>[];

  @override
  Future<dynamic> getPaymentWithdrawalMethodList() async =>
      _answer(<String, dynamic>{
        'data': <Object>[
          <String, dynamic>{
            'id': 3,
            'method_name': 'Bank',
            'method_fields': <Object>[]
          }
        ]
      });

  @override
  Future<dynamic> getPaymentInfoList(int? offset) async => _answer(accounts);

  @override
  Future<dynamic> addPaymentInfo(
      WithdrawAddModel withdrawAddModel, bool isUpdate) async {
    received.add(withdrawAddModel.toJson());

    return ApiResponse.withError('refused');
  }
}

const Map<String, dynamic> _riyals = <String, dynamic>{
  'key': 'SAR:1',
  'currency': 'SAR',
  'company': 'Lavkoo KSA',
  'market': 'SA',
  'withdrawable': 100,
  'in_cooling_period': false,
  'payout_eligible': true,
};

const Map<String, dynamic> _dinars = <String, dynamic>{
  'key': 'KWD:2',
  'currency': 'KWD',
  'company': 'Lavkoo Kuwait',
  'market': 'KW',
  'withdrawable': 12.3459,
  'in_cooling_period': false,
  'payout_eligible': true,
};

/// What the server answers a shop owed riyals by one company and dinars by another.
Map<String, dynamic> _owedIn(List<Map<String, dynamic>> accounts) =>
    <String, dynamic>{
      'balances': null,
      'withdrawable': null,
      'balances_by_currency': <Object>[],
      'totals_refused_because': 'this_account_holds_more_than_one_currency',
      'accounts': accounts,
      'requests': <Object>[
        <String, dynamic>{
          'reference': 'P-1',
          'amount': 7.125,
          'currency': 'KWD',
          'status': 'paid'
        }
      ],
      'in_cooling_period': false,
      'payout_eligible': true,
    };

Future<void> _open(WidgetTester tester, _SellerCenterServer server, Widget page,
    {ShopController? shop}) async {
  tester.view.physicalSize = const Size(1200, 3200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final SplashController splash = await loadedSplashController(
      config: moneyStoreConfig(
          currencyModel: 'multi_currency',
          symbolPosition: 'right',
          decimals: 2,
          currencies: <Map<String, dynamic>>[
            moneyStoreCurrency(1, r'$', 'USD', 1),
            moneyStoreCurrency(2, 'SR', 'SAR', 3.75)
          ]),
      shownCurrencyCode: 'SAR');
  final SellerCenterController sellerCenter =
      SellerCenterController(sellerCenterServiceInterface: server);
  await sellerCenter.getVerification();
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences preferences = await SharedPreferences.getInstance();

  await tester.pumpWidget(MultiProvider(
    providers: <ChangeNotifierProvider<ChangeNotifier>>[
      ChangeNotifierProvider<ThemeController>.value(
          value: ThemeController(sharedPreferences: preferences)),
      if (shop != null)
        ChangeNotifierProvider<ShopController>.value(value: shop),
      ChangeNotifierProvider<SplashController>.value(value: splash),
      ChangeNotifierProvider<SellerCenterController>.value(value: sellerCenter),
    ],
    child: MaterialApp(navigatorKey: navigatorKey, home: page),
  ));
  await tester.pumpAndSettle();
}

Future<_SellerCenterServer> _openSheet(
    WidgetTester tester, Map<String, dynamic> payouts) async {
  final _SellerCenterServer server = _SellerCenterServer(payouts: payouts);
  await _open(
      tester,
      server,
      Scaffold(
          body: RequestPayoutSheetWidget(
              payouts: PayoutOverviewModel.fromJson(payouts))));

  return server;
}

/// Opens the form of a bank account over the list a server answered, for the first account of it or for a new one.
Future<_ShopServer> _openAccount(
    WidgetTester tester, Map<String, dynamic> accounts,
    {bool update = false}) async {
  final _ShopServer server = _ShopServer(accounts);
  final ShopController shop = ShopController(shopServiceInterface: server);
  await shop.getPaymentWithdrawalMethodList();
  await shop.getPaymentInfoList(1);

  await _open(tester, _SellerCenterServer(), const SizedBox.shrink(),
      shop: shop);
  navigatorKey.currentState!.push(MaterialPageRoute<void>(
      builder: (_) => AddPaymentInfoScreen(
          formUpdate: update,
          paymentInfoData:
              update ? shop.paymentInformationModel!.data!.first : null)));
  await tester.pumpAndSettle();

  return server;
}

Future<void> _choose(WidgetTester tester, Finder field, String text) async {
  await tester.tap(field);
  await tester.pumpAndSettle();
  await tester.tap(find.textContaining(text).last);
  await tester.pumpAndSettle();
}

Future<void> _press(WidgetTester tester) async {
  await tester.tap(find.byType(CustomButtonWidget));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final Finder balances = find
      .byWidgetPredicate((Widget w) => w is DropdownButton<PayoutAccountModel>);
  final Finder lists =
      find.byWidgetPredicate((Widget w) => w is DropdownButton<String>);

  group('a payout of a shop owed money by two companies', () {
    testWidgets(
        'is asked for from the balance that is chosen, in its own money',
        (WidgetTester tester) async {
      final _SellerCenterServer server = await _openSheet(
          tester, _owedIn(<Map<String, dynamic>>[_riyals, _dinars]));

      await tester.enterText(find.byType(TextField), '5');
      await _press(tester);
      expect(server.received, isEmpty,
          reason: 'nobody has said which balance yet');
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      await _choose(tester, balances, 'market_kuwait');
      expect(
          tester.widget<TextField>(find.byType(TextField)).controller!.text, '',
          reason: 'an amount typed for one currency is not one of another');

      await tester.tap(find.text('max'));
      await tester.pump();
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
          '12.345',
          reason: 'cut to the fils and not rounded above the balance');
      await _press(tester);

      expect(server.received, <Map<String, Object?>>[
        <String, Object?>{'amount': 12.345, 'account': 'KWD:2'}
      ]);
    });

    testWidgets('is refused above the balance chosen, whatever another holds',
        (WidgetTester tester) async {
      final _SellerCenterServer server = await _openSheet(
          tester, _owedIn(<Map<String, dynamic>>[_riyals, _dinars]));

      await _choose(tester, balances, 'market_kuwait');
      await tester.enterText(find.byType(TextField), '50');
      await _press(tester);

      expect(find.text('amount_exceeds_withdrawable_balance'), findsOneWidget);
      expect(server.received, isEmpty);
    });

    testWidgets('comes from the only balance there is anything to ask from',
        (WidgetTester tester) async {
      final _SellerCenterServer server = await _openSheet(
          tester,
          _owedIn(<Map<String, dynamic>>[
            <String, dynamic>{..._riyals, 'in_cooling_period': true},
            _dinars
          ]));

      await tester.enterText(find.byType(TextField), '2.5');
      await _press(tester);

      expect(server.received, <Map<String, Object?>>[
        <String, Object?>{'amount': 2.5, 'account': 'KWD:2'}
      ]);
    });

    testWidgets('is shown each balance with what stands in its way',
        (WidgetTester tester) async {
      await _open(
          tester,
          _SellerCenterServer(
              payouts: _owedIn(<Map<String, dynamic>>[
            <String, dynamic>{..._riyals, 'in_cooling_period': true},
            <String, dynamic>{..._dinars, 'payout_eligible': false}
          ])),
          const PayoutsScreen());

      expect(find.text('market_saudi_arabia — Lavkoo KSA'), findsOneWidget);
      expect(find.text('market_kuwait — Lavkoo Kuwait'), findsOneWidget);
      expect(find.textContaining('12.345 KWD'), findsOneWidget);
      expect(find.text('7.125 KWD'), findsOneWidget,
          reason: 'a payout of dinars is not converted to riyals');
      expect(find.text('bank_details_recently_changed'), findsOneWidget);
      expect(find.text('kyc_verification_required'), findsOneWidget);
      expect(
          tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
          isNull,
          reason: 'neither may be asked from');
    });

    testWidgets('may be asked for while one of the balances allows it',
        (WidgetTester tester) async {
      await _open(
          tester,
          _SellerCenterServer(
              payouts: _owedIn(<Map<String, dynamic>>[
            <String, dynamic>{..._riyals, 'in_cooling_period': true},
            _dinars
          ])),
          const PayoutsScreen());

      expect(
          tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
          isNotNull);
    });
  });

  testWidgets(
      'a shop of one balance is asked nothing, and its balance is named',
      (WidgetTester tester) async {
    final _SellerCenterServer server =
        await _openSheet(tester, <String, dynamic>{
      'balances': <String, dynamic>{'available': 100},
      'withdrawable': 100,
      'accounts': <Object>[_riyals],
    });

    expect(balances, findsNothing);
    await tester.enterText(find.byType(TextField), '375');
    await _press(tester);

    expect(
        server.received,
        <Map<String, Object?>>[
          <String, Object?>{'amount': 100.0, 'account': 'SAR:1'}
        ],
        reason: 'the amount is converted as it always was');
  });

  testWidgets('a server that keeps one account is sent no name of one',
      (WidgetTester tester) async {
    final _SellerCenterServer server =
        await _openSheet(tester, <String, dynamic>{'withdrawable': 100});

    await tester.enterText(find.byType(TextField), '375');
    await _press(tester);

    expect(server.received.single['account'], isNull);
  });

  group('a document', () {
    Map<String, dynamic> papers(List<String> markets, {required bool every}) =>
        <String, dynamic>{
          'overall_status': 'pending',
          'required_documents': <String>['identity'],
          'documents': <Object>[
            <String, dynamic>{
              'id': 1,
              'document_type': 'identity',
              'country': 'KW'
            },
            <String, dynamic>{
              'id': 2,
              'document_type': 'identity',
              'country': null
            },
          ],
          'markets': markets,
          'may_serve_every_market': every,
          'status_by_market': <String, dynamic>{
            for (final String market in markets) market: 'pending'
          },
        };

    Future<_SellerCenterServer> openForm(
        WidgetTester tester, Map<String, dynamic> verification) async {
      final _SellerCenterServer server =
          _SellerCenterServer(verification: verification);
      await _open(
          tester, server, const Scaffold(body: SubmitDocumentSheetWidget()));

      return server;
    }

    testWidgets('is sent for the market that is chosen',
        (WidgetTester tester) async {
      final _SellerCenterServer server =
          await openForm(tester, papers(<String>['SA', 'KW'], every: true));

      await _choose(tester, lists.last, 'market_kuwait');
      await _press(tester);

      expect(server.received.single['market'], 'KW');
    });

    testWidgets('serves every market for who holds them all and says nothing',
        (WidgetTester tester) async {
      final _SellerCenterServer server =
          await openForm(tester, papers(<String>['SA', 'KW'], every: true));

      expect(find.text('every_market'), findsOneWidget);
      await _press(tester);

      expect(server.received.single['market'], MarketsOnOffer.everyMarket);
    });

    testWidgets('waits for a market from who holds some of them',
        (WidgetTester tester) async {
      final _SellerCenterServer server =
          await openForm(tester, papers(<String>['AE', 'KW'], every: false));

      await _press(tester);
      expect(server.received, isEmpty);
      expect(find.text('every_market'), findsNothing);
    });

    testWidgets('is sent for the one market of who holds one, unasked',
        (WidgetTester tester) async {
      final _SellerCenterServer server =
          await openForm(tester, papers(<String>['KW'], every: false));

      expect(lists, findsOneWidget, reason: 'the type of the document alone');
      await _press(tester);

      expect(server.received.single['market'], 'KW');
    });

    testWidgets('names no market to a server that asks for none',
        (WidgetTester tester) async {
      final _SellerCenterServer server =
          await openForm(tester, <String, dynamic>{
        'required_documents': <String>['identity']
      });

      await _press(tester);

      expect(server.received.single['market'], isNull);
    });

    testWidgets(
        'is listed with its market, and the shop with its standing in each',
        (WidgetTester tester) async {
      await _open(
          tester,
          _SellerCenterServer(
              verification: papers(<String>['SA', 'KW'], every: true)),
          const VerificationScreen());

      expect(find.text('market: market_kuwait'), findsOneWidget);
      expect(find.text('market: every_market'), findsOneWidget);
      expect(find.text('market_saudi_arabia'), findsOneWidget);
    });
  });

  group('a bank account', () {
    Map<String, dynamic> accounts({String? country, bool every = true}) =>
        <String, dynamic>{
          'data': <Object>[
            <String, dynamic>{
              'id': 9,
              'method_name': 'Mine',
              'method_info': <String, dynamic>{},
              'is_active': true,
              'country': country,
              'withdraw_method': <String, dynamic>{
                'id': 3,
                'method_name': 'Bank'
              }
            }
          ],
          'markets': <String>['SA', 'KW'],
          'may_serve_every_market': every,
        };

    Future<void> save(WidgetTester tester) async {
      await tester.tap(find.byType(CustomButtonWidget).last);
      await tester.pumpAndSettle();
    }

    testWidgets('is added for the market that is chosen',
        (WidgetTester tester) async {
      final _ShopServer server =
          await _openAccount(tester, accounts(every: false));
      await tester.enterText(find.byType(TextField).first, 'Kuwait account');
      await _choose(tester, lists.first, 'Bank');

      await save(tester);
      expect(server.received, isEmpty, reason: 'no market is chosen yet');
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      await _choose(tester, lists.last, 'market_kuwait');
      await save(tester);

      expect(server.received.single['market'], 'KW');
    });

    testWidgets('keeps its market when it is edited',
        (WidgetTester tester) async {
      final _ShopServer server =
          await _openAccount(tester, accounts(country: 'KW'), update: true);

      expect(find.text('market_kuwait'), findsOneWidget);
      await save(tester);

      expect(server.received.single['market'], 'KW');
    });

    testWidgets('asks nothing of a shop whose server names no markets',
        (WidgetTester tester) async {
      final _ShopServer server = await _openAccount(
          tester, accounts()..remove('markets'),
          update: true);

      expect(lists, findsOneWidget, reason: 'the way of being paid alone');
      await save(tester);

      expect(server.received.single.containsKey('market'), isFalse);
    });

    test('is read with its market, and the markets one may be for', () {
      final PaymentInformationModel list =
          PaymentInformationModel.fromJson(<String, dynamic>{
        'data': <Object>[
          <String, dynamic>{'id': 1, 'country': 'KW'},
          <String, dynamic>{'id': 2}
        ],
        'markets': <String>['SA', 'KW'],
        'may_serve_every_market': true,
      });

      expect(list.data!.map((PaymentInfoData row) => row.country),
          <String?>['KW', null]);
      expect(list.markets!.choices, <String>['', 'SA', 'KW']);
      expect(list.markets!.choiceOf(null), MarketsOnOffer.everyMarket);
      expect(list.markets!.choiceOf('BH'), isNull);
      expect(PaymentInformationModel.fromJson(<String, dynamic>{}).markets,
          isNull);
    });

    test('is sent with its market, and with no such field where none was asked',
        () {
      expect(WithdrawAddModel(market: 'KW').toJson()['market'], 'KW');
      expect(WithdrawAddModel(market: MarketsOnOffer.everyMarket).toJson(),
          containsPair('market', ''));
      expect(WithdrawAddModel().toJson().containsKey('market'), isFalse);
    });
  });
}
