import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/services/splash_service_interface.dart';

import 'market_money/support/money_store.dart';

/// Answers the first time and never again.
class _AnswersOnce extends Fake implements SplashServiceInterface {
  bool _hasAnswered = false;

  @override
  Future<dynamic> getConfig() async {
    if (_hasAnswered) return ApiResponse.withError('something_went_wrong');
    _hasAnswered = true;

    return ApiResponse.withSuccess(Response<Map<String, dynamic>>(
        requestOptions: RequestOptions(path: '/config'),
        statusCode: 200,
        data: moneyStoreConfig(
            currencyModel: 'single_currency',
            symbolPosition: 'right',
            currencies: <Map<String, dynamic>>[
              moneyStoreCurrency(1, 'SAR', 'SAR', 1),
              moneyStoreCurrency(2, r'$', 'USD', 1),
            ])));
  }

  @override
  String getCurrency() => 'SAR';
}

/// The settings are asked for again while the app is in use: when a way of delivery is kept, when the page of the shop is pulled down,
/// when the platform says that it closes. They used to be emptied first, so every amount on the open page broke until the answer came,
/// and for good when it did not.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the settings stay while new ones are on their way', () async {
    final SplashController splash =
        SplashController(serviceInterface: _AnswersOnce());
    expect(await splash.initConfig(), isTrue);

    final Future<bool> askedAgain = splash.initConfig();
    expect(splash.configModel?.currencySymbolPosition, 'right');

    expect(await askedAgain, isFalse);
    expect(splash.configModel?.currencySymbolPosition, 'right',
        reason: 'an answer that does not come takes nothing away');
  });
}
