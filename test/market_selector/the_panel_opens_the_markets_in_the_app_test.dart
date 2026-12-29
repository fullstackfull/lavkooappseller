import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/dio_client.dart';
import 'package:syriacosmeticsmanger/data/datasource/remote/dio/logging_interceptor.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/services/splash_service_interface.dart';
import 'package:syriacosmeticsmanger/features/storefront/controllers/seller_market_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/storefront_config.dart';
import 'package:syriacosmeticsmanger/features/storefront/storefront_dependencies.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

import 'support/market_support.dart';
import 'support/recording_adapter.dart';

/// The platform as the seller's telephone reaches it as the app opens: its settings, with what its switch for several countries says.
class _Platform extends Fake implements SplashServiceInterface {
  bool? sellsInSeveralCountries;

  @override
  Future<dynamic> getConfig() async =>
      ApiResponse.withSuccess(Response<dynamic>(
        requestOptions: RequestOptions(path: AppConstants.configUri),
        statusCode: 200,
        data: <String, dynamic>{
          'system_default_currency': 1,
          'currency_list': <dynamic>[
            <String, dynamic>{'id': 1, 'code': 'SAR', 'exchange_rate': 1},
          ],
          'colors': <dynamic>[],
          'unit': <dynamic>[],
          if (sellsInSeveralCountries != null)
            'sells_in_several_countries': sellsInSeveralCountries,
        },
      ));

  @override
  String getCurrency() => '';
}

/// The owner turns several countries on or off in the panel, and the app follows without a new build. It took a build of its own, so a
/// seller of a shop that opened a second country worked in the first alone.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late GetIt app;
  late _Platform platform;
  late RecordingAdapter network;

  setUp(() async {
    app = GetIt.asNewInstance();
    platform = _Platform();
    network = RecordingAdapter();
    final SharedPreferences preferences = await preferencesWith();
    final DioClient client = DioClient(AppConstants.baseUrl, Dio(),
        loggingInterceptor: LoggingInterceptor(),
        sharedPreferences: preferences);
    client.dio!.httpClientAdapter = network;
    app
      ..registerSingleton<SharedPreferences>(preferences)
      ..registerSingleton<DioClient>(client);
    registerStorefrontDependencies(app);
  });
  tearDown(() => StorefrontConfig.openWith(sellsInSeveralCountries: null));

  SplashController open() => SplashController(
        serviceInterface: platform,
        onOpening: (config) => openWithTheMarketsOfTheShop(app,
            sellsInSeveralCountries: config.sellsInSeveralCountries),
      );

  Future<Object?> theMarketOfTheNextRequest() async {
    await app<DioClient>().get('/api/v3/seller/orders');

    return network.last.header(AppConstants.storefrontHeader);
  }

  for (final (bool? said, bool isOn) in <(bool?, bool)>[
    (true, true),
    (false, false),
    (null, StorefrontConfig.isBuiltIn),
  ]) {
    test('the app opens as the shop says: $said', () async {
      platform.sellsInSeveralCountries = said;

      expect(await open().initConfig(), isTrue);

      expect(StorefrontConfig.enabled, isOn);
      expect(app.isRegistered<SellerMarketController>(), isOn);
      expect(await theMarketOfTheNextRequest(), isOn ? 'SA' : isNull);
    });
  }

  test('and stays as it opened until it is opened again', () async {
    platform.sellsInSeveralCountries = false;
    final SplashController session = open();
    await session.initConfig();

    platform.sellsInSeveralCountries = true;
    await session.initConfig();
    expect(StorefrontConfig.enabled, isFalse,
        reason: 'a page drawn for no market is not left half way');

    await open().initConfig();
    expect(StorefrontConfig.enabled, isTrue);
    expect(await theMarketOfTheNextRequest(), 'SA');
  });
}
