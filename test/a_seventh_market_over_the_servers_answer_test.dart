import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/logging_interceptor.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/product_scan_refusal_model.dart';
import 'package:syriacosmeticsmanger/features/storefront/controllers/seller_market_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/seller_market_grant.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/platform_default_market_source.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/seller_markets_source.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/features/storefront/seller_market_choice.dart';
import 'package:syriacosmeticsmanger/features/storefront/stored_server_markets.dart';
import 'package:syriacosmeticsmanger/notification/models/notification_body.dart';
import 'package:syriacosmeticsmanger/notification/notification_market.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// The app learns its markets from the server, not from a list inside itself: Jordan, which no build of this app was made for, is worked in
/// like any other market.
///
/// The answers are the SERVER'S. `ASeventhMarketIsToldToBothAppsTest` in `fullstackfull/lavkoo` configures the market, asks its real routes
/// and records what they say; `tool/sync_seller_v3_shapes.sh` carries the two files here. They go through the real client and the real
/// sources, over a network that is not there.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the picker offers it, with the money the server gave it', () async {
    final _App app = await _started(await _device());

    expect(_codesOf(app.markets.markets), <String>['JO', 'KW', 'SA'],
        reason: 'the markets the server listed, and not the six of the build');

    final MarketScope jordan = app.markets.marketNamed('JO')!;
    expect(jordan.currencyCode, 'JOD');
    expect(jordan.decimals, 3);
  });

  test(
      'a seller who chose it works in it: requests name it, prices are its own',
      () async {
    final _App app = await _started(await _device());

    expect(await app.markets.choose(app.markets.marketNamed('JO')!), isTrue);
    await app.client.get('/api/v3/seller/anything');

    expect(app.markets.market.countryCode, 'JO');
    expect(app.server.asked.last.headers[AppConstants.storefrontHeader], 'JO');
    expect(
        MarketMoney.fromPreferences(app.device)!
            .amountWithCurrency(1234.5, markOnRight: true),
        '1,234.500 JOD');
  });

  test('and still does after a start with no network', () async {
    final SharedPreferences device = await _device();
    final _App app = await _started(device);
    await app.markets.choose(app.markets.marketNamed('JO')!);

    final _App offline = await _started(device, online: false);

    expect(offline.markets.market.countryCode, 'JO');
    expect(offline.markets.market.currencyCode, 'JOD');
    expect(_codesOf(offline.markets.markets), contains('JO'));
  });

  test('a notification of it switches to it, and only for a seller who has it',
      () async {
    final _App app = await _started(await _device());
    final NotificationBody push = NotificationBody.fromJson(<String, dynamic>{
      'type': 'order',
      'order_id': '7',
      'storefront': 'JO'
    });

    NotificationMarketDecision decided(List<String> granted) =>
        NotificationMarket.decide(
          push,
          storefrontsEnabled: true,
          current: app.markets.market,
          grant: SellerMarketGrant.fromPrincipal(
              <String, dynamic>{'allowed_markets': granted}),
          marketNamed: app.markets.marketNamed,
        );

    expect(decided(<String>['SA', 'JO']).verdict, MarketVerdict.switchFirst);
    expect(decided(<String>['SA', 'JO']).market?.currencyCode, 'JOD');
    expect(decided(<String>['SA']).verdict, MarketVerdict.notGranted);
  });

  test('the platform\'s default may be it, whichever answer arrives first',
      () async {
    final SharedPreferences device = await _device();
    final _App app = await _app(device, defaultMarket: 'JO');

    await app.markets.refreshPlatformDefault();
    expect(app.markets.market, MarketScope.defaultScope,
        reason: 'nothing on this device says yet what money Jordan has');

    int told = 0;
    app.markets.addListener(() => told++);
    await app.markets.refreshMarkets();

    expect(app.markets.market.countryCode, 'JO');
    expect(told, 1, reason: 'and the screens are told that the market moved');
  });

  test('a scanned code of it can be looked up in it', () {
    expect(const ScanCandidateModel(id: 1, name: 'x', country: 'jo').marketCode,
        'JO');
  });

  test('the server says what money each market has, one of the six included',
      () async {
    final SharedPreferences device = await _device(<String, Object>{
      AppConstants.storefrontCountry: 'QA',
      AppConstants.storefrontServerMarkets:
          '[{"country":"QA","currency":"USD","currency_decimals":2},{"country":"KW","currency":"KWD"}]',
    });
    final StoredServerMarkets listed = StoredServerMarkets(device);

    expect(MarketMoney.fromPreferences(device)!.currencyCode, 'USD');
    expect(listed.marketNamed('KW')!.decimals, 3,
        reason: 'an answer without the scale keeps the one of the dinar');
    expect(listed.marketNamed('OM'), MarketScope.oman,
        reason: 'and the build answers for what the server did not list');
  });
}

class _App {
  const _App(this.device, this.client, this.server, this.markets);

  final SharedPreferences device;
  final DioClient client;
  final _Server server;
  final SellerMarketController markets;
}

List<String?> _codesOf(List<MarketScope> markets) =>
    markets.map((MarketScope market) => market.countryCode).toList();

Future<SharedPreferences> _device(
    [Map<String, Object> holding = const <String, Object>{}]) async {
  SharedPreferences.setMockInitialValues(holding);

  return SharedPreferences.getInstance();
}

/// The app over [device] and a server that answers with the recorded files.
Future<_App> _app(SharedPreferences device,
    {bool online = true, String? defaultMarket}) async {
  final _Server server = _Server(online: online, defaultMarket: defaultMarket);
  final DioClient client = DioClient(
    AppConstants.baseUrl,
    Dio(),
    loggingInterceptor: LoggingInterceptor(),
    sharedPreferences: device,
    storefrontsEnabled: true,
  );
  client.dio!.httpClientAdapter = server;

  return _App(
    device,
    client,
    server,
    SellerMarketController(
      marketChoice: SellerMarketChoice(device, enabled: true),
      onMarketSwitched: () async {},
      defaultMarketSource: PlatformDefaultMarketSource(client),
      marketsSource: SellerMarketsSource(client),
      storedMarkets: StoredServerMarkets(device),
    ),
  );
}

/// The app as it starts: it asks which markets there are.
Future<_App> _started(SharedPreferences device, {bool online = true}) async {
  final _App app = await _app(device, online: online);
  await app.markets.refreshPlatformDefault();
  await app.markets.refreshMarkets();

  return app;
}

class _Server implements HttpClientAdapter {
  _Server({required this.online, this.defaultMarket});

  final bool online;

  /// Another default than the recorded one, as an administrator would set it.
  final String? defaultMarket;

  final List<RequestOptions> asked = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    asked.add(options);
    if (!online) {
      throw DioException.connectionError(
          requestOptions: options, reason: 'no network');
    }

    return ResponseBody.fromString(
      switch (options.uri.path) {
        AppConstants.storefrontsUri => _recorded('storefronts').replaceFirst(
            '"default_country": "SA"',
            '"default_country": "${defaultMarket ?? 'SA'}"'),
        AppConstants.sellerMarketsUri => _recorded('seller-markets'),
        _ => '{}',
      },
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  static String _recorded(String name) =>
      File('test/fixtures/a_seventh_market/$name.json').readAsStringSync();

  @override
  void close({bool force = false}) {}
}
