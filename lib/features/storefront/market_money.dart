import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/offered_market.dart';
import 'package:syriacosmeticsmanger/features/storefront/stored_server_markets.dart';
import 'package:syriacosmeticsmanger/features/storefront/storefront_config.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// How money is written in the market a seller works in.
///
/// The server answers each storefront's amounts in that storefront's own
/// currency, so in a market an amount is already in the market's currency: it is
/// never multiplied by an exchange rate, it carries the currency code of the
/// market, and it has the decimals of that currency. [current] is null while
/// storefronts are off, while no GCC market is stored and in All Markets; the
/// shared currency settings of the config write the money then, as they always
/// have.
class MarketMoney {
  const MarketMoney._({required this.currencyCode, required this.decimals});

  final String currencyCode;
  final int decimals;

  /// Digits read past the decimals before an amount is cut, so that an amount
  /// that floating point puts a hair under a whole unit of its last decimal,
  /// such as 4.35 * 100 = 434.99999999999994, is not cut one unit short.
  static const int _guardDigits = 4;

  static ValueGetter<MarketMoney?> _lookUp = fromStoredMarket;

  /// The money of [scope], or null for All Markets, which has no currency.
  static MarketMoney? forScope(MarketScope scope) {
    final String? currencyCode = scope.currencyCode;
    final int? decimals = scope.decimals;
    if (currencyCode == null || decimals == null) {
      return null;
    }

    return MarketMoney._(currencyCode: currencyCode, decimals: decimals);
  }

  /// The money of an amount that names its own currency, whatever market the
  /// seller works in. Without [decimals] they are those of the currency itself.
  static MarketMoney forCurrency(String currencyCode, {int? decimals}) {
    return MarketMoney._(
        currencyCode: currencyCode,
        decimals: decimals ?? MarketScope.decimalsOfCurrency(currencyCode));
  }

  /// The money of the market [preferences] hold, or null when they hold no
  /// market this app can write money in.
  ///
  /// The markets the SERVER last listed say what money it is (A1-429), and the
  /// six COMPILED into [MarketScope] stay the floor for a device that has never
  /// been online: [StoredServerMarkets.marketNamed] reads them in that order.
  static MarketMoney? fromPreferences(SharedPreferences preferences) {
    final Object? stored = preferences.get(AppConstants.storefrontCountry);
    final String? country = stored is String ? stored : null;
    final MarketScope? scope =
        StoredServerMarkets(preferences).marketNamed(country);

    return scope == null ? null : forScope(scope);
  }

  /// The money of the market the app has stored in the preferences registered
  /// with the service locator, or null when none are registered.
  static MarketMoney? fromRegisteredPreferences() {
    final GetIt locator = GetIt.instance;

    return locator.isRegistered<SharedPreferences>()
        ? fromPreferences(locator<SharedPreferences>())
        : null;
  }

  /// The money of the market the seller works in now, or null when the shared
  /// currency settings of the config write the money.
  static MarketMoney? current() => _lookUp();

  /// The money the amounts of a product are written, typed and sent in: the one
  /// the server names beside them, or [current] for an answer that names none.
  /// Null when the shared currency settings of the config write them.
  static MarketMoney? of(ProductMoney? money) =>
      money == null ? current() : money.market;

  /// Makes [current] answer with [lookUp] until it is given null again, so that
  /// a test works in a market without storing one.
  @visibleForTesting
  static void lookUpWith(ValueGetter<MarketMoney?>? lookUp) {
    _lookUp = lookUp ?? fromStoredMarket;
  }

  /// The money of the market stored in the registered preferences while
  /// storefronts are [enabled], and null while they are off. [enabled] is what
  /// the shop said as the app opened, unless a test gives the other answer.
  @visibleForTesting
  static MarketMoney? fromStoredMarket({bool? enabled}) =>
      enabled ?? StorefrontConfig.enabled ? fromRegisteredPreferences() : null;

  /// The formatters of a field that takes money. In a market they are the
  /// shared [MoneyInputFormatter] with the decimals of the market's currency;
  /// outside one they are [outsideMarket], which is what the field had before,
  /// or null to keep the formatters the field's widget picks itself.
  static List<TextInputFormatter>? inputFormatters(
      {List<TextInputFormatter>? outsideMarket}) {
    final MarketMoney? market = current();

    return market == null
        ? outsideMarket
        : <TextInputFormatter>[MoneyInputFormatter(decimals: market.decimals)];
  }

  /// The keyboard of a field that takes money. In a market it is the one with a
  /// decimal point, which the number pad of a phone can lack and the currencies
  /// of the market need; outside one it is [outsideMarket], which is what the
  /// field had before.
  static TextInputType keyboardType({required TextInputType outsideMarket}) =>
      current() == null
          ? outsideMarket
          : const TextInputType.numberWithOptions(decimal: true);

  /// [amount] as digits with the decimals of the currency, without the currency
  /// code or grouping: the form an amount is typed and parsed in. [truncate]
  /// cuts the amount instead of rounding it, so a balance is never shown higher
  /// than it is.
  String amountText(double amount, {bool truncate = false}) {
    final String text = truncate ? _truncated(amount) : _rounded(amount);

    return double.parse(text) == 0 ? text.replaceFirst('-', '') : text;
  }

  /// [amount] as a price: grouped in thousands, with the currency code on the
  /// right of the digits when [markOnRight], and on the left otherwise; or as
  /// [language] writes the two.
  String amountWithCurrency(double amount,
      {required bool markOnRight, bool truncate = false, String? language}) {
    final String digits =
        amountGrouped(amount, truncate: truncate, language: language);

    return AmountInWords.besideItsMark(digits,
            mark: currencyCode, language: language) ??
        (markOnRight ? '$digits $currencyCode' : '$currencyCode $digits');
  }

  /// [amount] grouped in thousands, without a mark: the figure of a group that
  /// is named by its currency already. The marks between its digits are those of
  /// [language].
  String amountGrouped(double amount,
          {bool truncate = false, String? language}) =>
      AmountInWords.figure(_grouped(amountText(amount, truncate: truncate)),
          language: language);

  /// Commas in the whole part only, so that none lands among the decimals.
  static String _grouped(String amount) {
    final List<String> parts = amount.split('.');
    final String wholePart = parts.first.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match match) => '${match[1]},',
    );

    return <String>[wholePart, ...parts.skip(1)].join('.');
  }

  String _rounded(double amount) {
    final num scale = pow(10.0, decimals);

    return ((amount * scale).roundToDouble() / scale).toStringAsFixed(decimals);
  }

  String _truncated(double amount) {
    if (!amount.isFinite) {
      return amount.toString();
    }

    final String guarded = amount.toStringAsFixed(decimals + _guardDigits);
    final int point = guarded.length - decimals - _guardDigits - 1;

    // Money without decimals ends before the point, not on it.
    return guarded.substring(0, decimals == 0 ? point : point + 1 + decimals);
  }
}

/// The money the amounts of ONE product are in, as the server says it beside
/// them.
///
/// One list holds the products of several markets while the app works in one of
/// them, so the market the app works in does not name the money of a row. The
/// server does, with the keys its list of markets has: `currency` and
/// `currency_decimals`.
class ProductMoney {
  const ProductMoney._(this.market);

  /// The money of the product's own market, or null when the platform's
  /// settings price the product: its amounts are written at the rate and with
  /// the symbol of the config then, whichever market the app works in.
  final MarketMoney? market;

  /// Whether amounts in [money] can stand in a product that is priced in the money
  /// the app works in: an amount of one market says nothing in another.
  static bool isThatOfTheApp(ProductMoney? money) =>
      MarketMoney.of(money)?.currencyCode == MarketMoney.current()?.currencyCode;

  /// What [answer] says of a product's money, or null when it says nothing, as
  /// a server that has not learnt the keys does. The amounts are then written
  /// as they always were, in the money of the market the app works in.
  static ProductMoney? fromJson(Map<String, dynamic> answer) {
    if (!answer.containsKey('currency')) {
      return null;
    }

    final Object? currency = answer['currency'];

    return ProductMoney._(
      currency is String && currency.trim().isNotEmpty
          ? MarketMoney._(
              currencyCode: currency.trim().toUpperCase(),
              decimals: OfferedMarket.decimalsFrom(answer['currency_decimals']),
            )
          : null,
    );
  }
}

/// An amount of money typed by hand: digits, one decimal point and at most
/// [decimals] digits after it. A digit typed beyond that is refused as it is
/// typed, so what a seller reads in the field is what is sent.
class MoneyInputFormatter extends FilteringTextInputFormatter {
  MoneyInputFormatter({required this.decimals})
      : super.allow(RegExp('^\\d*\\.?\\d{0,$decimals}'));

  final int decimals;
}
