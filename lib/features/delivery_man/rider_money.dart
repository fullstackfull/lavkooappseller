import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/rider_balance_model.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';

/// How the money of a delivery man is written: in the currency it is held in,
/// which need not be the one the seller works in or reads amounts in.
class RiderMoney {
  const RiderMoney._();

  /// An amount of a row that names its currency. A row that names none, and one
  /// in the store's only currency, is written as it always was.
  static String ofRow(
      BuildContext context, double? amount, String? currencyCode) {
    final SplashController splash =
        Provider.of<SplashController>(context, listen: false);
    final bool isTheStoresOwn = !_storeConverts(splash) &&
        MarketMoney.current() == null &&
        currencyCode == splash.defaultCurrency?.code;

    return currencyCode == null || currencyCode.isEmpty || isTheStoresOwn
        ? PriceConverter.convertPrice(context, amount)
        : _written(splash, amount ?? 0, MarketMoney.forCurrency(currencyCode));
  }

  /// An amount of one balance, which stands beside balances of other currencies
  /// and so always says its own.
  static String ofBalance(
          BuildContext context, RiderBalance balance, double amount) =>
      _written(
          Provider.of<SplashController>(context, listen: false),
          amount,
          MarketMoney.forCurrency(balance.currencyCode,
              decimals: balance.decimals));

  /// One line for each balance, for a place that shows one figure.
  static String ofEach(BuildContext context, List<RiderBalance> balances,
          double Function(RiderBalance balance) figure) =>
      balances
          .map((RiderBalance balance) =>
              ofBalance(context, balance, figure(balance)))
          .join('\n');

  static String _written(
          SplashController splash, double amount, MarketMoney money) =>
      money.amountWithCurrency(amount,
          markOnRight: splash.configModel?.currencySymbolPosition == 'right');

  static bool _storeConverts(SplashController splash) =>
      splash.configModel?.currencyModel != 'single_currency';
}
