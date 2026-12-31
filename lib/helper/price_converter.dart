import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';

/// The formatter of every amount the app shows. A function that is given the [ProductMoney] of the product an amount belongs to writes it in
/// that money; without one it asks which market the app works in. The decimals
/// are always those of the currency the amount is in.
class PriceConverter {
  static String convertPrice(BuildContext context, double? price,
      {double? discount, String? discountType, ProductMoney? money}) {
    final splashProvider =
        Provider.of<SplashController>(context, listen: false);
    if (discount != null && discountType != null) {
      if (discountType == 'amount' || discountType == 'flat') {
        price = price! - discount;
      } else if (discountType == 'percent' || discountType == 'percentage') {
        price = price! - ((discount / 100) * price);
      }
    }

    final market = money == null ? _moneyAt(context) : money.market;
    if (market != null) {
      return market.amountWithCurrency(price!,
          markOnRight: _isTheMarkOnTheRight(splashProvider),
          language: AmountInWords.languageOf(context));
    }

    return _withTheMarkOfThePlatform(
        context,
        splashProvider,
        _moneyOfThePlatform(splashProvider).amountGrouped(
            _inTheMoneyOfThePlatform(splashProvider, price!)));
  }

  static String convertPriceForWithdraw(BuildContext context, double? price,
      {double? discount, String? discountType}) {
    final splashProvider =
        Provider.of<SplashController>(context, listen: false);
    if (discount != null && discountType != null) {
      if (discountType == 'amount' || discountType == 'flat') {
        price = price! - discount;
      } else if (discountType == 'percent' || discountType == 'percentage') {
        price = price! - ((discount / 100) * price);
      }
    }

    final market = MarketMoney.current();
    if (market != null) {
      return market.amountWithCurrency(price!,
          markOnRight: _isTheMarkOnTheRight(splashProvider),
          truncate: true,
          language: AmountInWords.languageOf(context));
    }

    return _withTheMarkOfThePlatform(
        context,
        splashProvider,
        _moneyOfThePlatform(splashProvider).amountGrouped(
            _inTheMoneyOfThePlatform(splashProvider, price!), truncate: true));
  }

  static double? convertWithDiscount(BuildContext context, double? price,
      double? discount, String? discountType) {
    if (discountType == 'amount' || discountType == 'flat') {
      price = price! - discount!;
    } else if (discountType == 'percent' || discountType == 'percentage') {
      price = price! - ((discount! / 100) * price);
    }
    return price;
  }

  static String convertPriceWithoutSymbol(BuildContext context, double? price,
      {double? discount, String? discountType, ProductMoney? money}) {
    final splashProvider =
        Provider.of<SplashController>(context, listen: false);

    if (discount != null && discountType != null) {
      if (discountType == 'amount' || discountType == 'flat') {
        price = price! - discount;
      } else if (discountType == 'percent' || discountType == 'percentage') {
        price = price! - ((discount / 100) * price);
      }
    }

    final market = money == null ? _moneyAt(context) : money.market;
    if (market != null) {
      return market.amountText(price!);
    }

    return _moneyOfThePlatform(splashProvider).amountText(
        _inTheMoneyOfThePlatform(splashProvider, price!));
  }

  /// [price] as it is read beside others of the same currency, which is named once for all of them.
  static String convertPriceWithoutMark(BuildContext context, double price) {
    final MarketMoney? market = _moneyAt(context);
    final String? language = AmountInWords.languageOf(context);
    if (market != null) {
      return market.amountGrouped(price, language: language);
    }

    final SplashController splashProvider =
        Provider.of<SplashController>(context, listen: false);
    return _moneyOfThePlatform(splashProvider)
        .amountGrouped(_inTheMoneyOfThePlatform(splashProvider, price),
            language: language);
  }

  static String convertPriceWithoutSymbolForWithdraw(
      BuildContext context, double? price,
      {double? discount, String? discountType}) {
    final splashProvider =
        Provider.of<SplashController>(context, listen: false);

    if (discount != null && discountType != null) {
      if (discountType == 'amount' || discountType == 'flat') {
        price = price! - discount;
      } else if (discountType == 'percent' || discountType == 'percentage') {
        price = price! - ((discount / 100) * price);
      }
    }

    final market = MarketMoney.current();
    if (market != null) {
      return market.amountText(price!, truncate: true);
    }

    return _moneyOfThePlatform(splashProvider).amountText(
        _inTheMoneyOfThePlatform(splashProvider, price!), truncate: true);
  }

  static String reverseConvertPriceWithoutSymbol(
      BuildContext context, double? localPrice,
      {double? discount,
      String? discountType,
      bool removeDecimalPoint = false}) {
    if (localPrice == null) return '0.00'; // Handle null price

    final splashProvider =
        Provider.of<SplashController>(context, listen: false);
    bool singleCurrency =
        splashProvider.configModel!.currencyModel == 'single_currency';

    // Reverse currency conversion: Convert the local price back to the base price (USD)
    if (!singleCurrency &&
        MarketMoney.current() == null &&
        splashProvider.myCurrency != null &&
        splashProvider.usdCurrency != null) {
      localPrice = localPrice /
          splashProvider.myCurrency!.exchangeRate! *
          splashProvider.usdCurrency!.exchangeRate!;
    }

    // Apply reverse discount if discount and type are provided
    if (discount != null && discountType != null) {
      if (discountType == 'amount' || discountType == 'flat') {
        localPrice = localPrice + discount;
      } else if (discountType == 'percent' || discountType == 'percentage') {
        localPrice = localPrice / (1 - (discount / 100));
      }
    }

    // Format the final price with the correct number of decimals

    if (removeDecimalPoint) {
      return localPrice.toString();
    } else {
      return localPrice.toString();
    }
  }

  static double systemCurrencyToDefaultCurrency(
      double price, BuildContext context) {
    final splashProvider =
        Provider.of<SplashController>(context, listen: false);
    bool singleCurrency =
        splashProvider.configModel!.currencyModel == 'single_currency';
    if (singleCurrency) {
      return price / 1;
    } else {
      return price;
    }
  }

  static double convertAmount(double amount, BuildContext context,
      {ProductMoney? money}) {
    final splashProvider =
        Provider.of<SplashController>(context, listen: false);
    final market = money == null ? _moneyAt(context) : money.market;
    if (market != null) {
      return double.parse(market.amountText(amount));
    }
    return double.parse(_moneyOfThePlatform(splashProvider).amountText(amount *
        splashProvider.myCurrency!.exchangeRate! *
        (1 / splashProvider.usdCurrency!.exchangeRate!)));
  }

  static String percentageCalculation(BuildContext context, double? price,
      double? discount, String? discountType) {
    return '-${(discountType == 'percent' || discountType == 'percentage') ? AmountInWords.percent('${discount == discount?.roundToDouble() ? discount?.toInt() : discount}', language: AmountInWords.languageOf(context)) : convertPrice(context, discount)}';
  }

  static String discountCalculationWithOutSymbol(
      BuildContext context, double price, double discount, String? discountType,
      {bool convertCurrency = true}) {
    final splashProvider =
        Provider.of<SplashController>(context, listen: false);
    final market = MarketMoney.current();

    if (discountType == 'amount') {
      discount = discount;
    } else if (discountType == 'percent') {
      discount = ((discount / 100) * price);
    }

    if (discountType == 'percent' && convertCurrency && market == null) {
      discount = ((discount *
          splashProvider.myCurrency!.exchangeRate! *
          (1 / splashProvider.usdCurrency!.exchangeRate!)));
    }

    return (market ?? _moneyOfThePlatform(splashProvider))
        .amountText(discount);
  }

  static String discountCalculation(BuildContext context, double price,
      double discount, String? discountType) {
    final splashProvider =
        Provider.of<SplashController>(context, listen: false);
    if (discountType == 'amount') {
      discount = discount;
    } else if (discountType == 'percent') {
      discount = ((discount / 100) * price);
    }
    final market = MarketMoney.current();
    if (market != null) {
      return AmountInWords.typed(market.amountText(discount),
          mark: market.currencyCode,
          language: AmountInWords.languageOf(context));
    }
    return AmountInWords.typed(
        _moneyOfThePlatform(splashProvider).amountText(discount),
        mark: '${splashProvider.myCurrency!.symbol}',
        language: AmountInWords.languageOf(context));
  }

  static String currencyMark(BuildContext context, {ProductMoney? money}) {
    final market = money == null ? _moneyAt(context) : money.market;
    if (market != null) {
      return market.currencyCode;
    }
    return Provider.of<SplashController>(context, listen: false)
        .myCurrency!
        .symbol!;
  }

  /// [price] as it was typed, in [money] or in the money the app writes: at no rate, but with its mark.
  static String getUnitCurrency(BuildContext context, double? price,
      {ProductMoney? money}) {
    final splashProvider =
        Provider.of<SplashController>(context, listen: false);

    final market = money == null ? MarketMoney.current() : money.market;
    if (market != null) {
      return market.amountWithCurrency(price!,
          markOnRight: _isTheMarkOnTheRight(splashProvider),
          language: AmountInWords.languageOf(context));
    }

    return _withTheMarkOfThePlatform(context, splashProvider,
        _moneyOfThePlatform(splashProvider).amountGrouped(price!));
  }

  /// [amount] of a group that names its own [currencyCode], in that currency and
  /// never converted: a dinar with its three decimals beside a riyal with its
  /// two, whichever market the app works in.
  static String amountOfCurrency(
          BuildContext context, double amount, String currencyCode) =>
      _moneyOf(Provider.of<SplashController>(context, listen: false),
              currencyCode)
          .amountGrouped(amount,
              language: AmountInWords.languageOf(context));

  /// [amount] of a running balance that holds the sales of [currencies], whichever market the app works in. One currency is
  /// written with its own mark; several added together are no amount of money and are written without one, saying so.
  static String amountOfBalance(BuildContext context, double amount, List<String> currencies,
      {bool truncate = false}) {
    final SplashController splashProvider = Provider.of<SplashController>(context, listen: false);
    if (currencies.isEmpty) return truncate ? convertPriceForWithdraw(context, amount) : convertPrice(context, amount);
    final List<MarketMoney> moneys = <MarketMoney>[for (final String code in currencies) _moneyOf(splashProvider, code)];
    if (moneys.length == 1) {
      return moneys.single.amountWithCurrency(amount,
          markOnRight: _isTheMarkOnTheRight(splashProvider),
          truncate: truncate,
          language: AmountInWords.languageOf(context));
    }
    final MarketMoney finest = moneys.reduce((MarketMoney one, MarketMoney other) => other.decimals > one.decimals ? other : one);

    return '${finest.amountGrouped(amount, truncate: truncate, language: AmountInWords.languageOf(context))} (${currencies.join(' + ')})';
  }

  /// [amount], already in the money the app writes, as the digits of a field:
  /// no mark, no grouping and no rate.
  static String amountToType(BuildContext context, double amount) =>
      _moneyInForce(context).amountText(amount);

  /// How many decimals an amount typed in the money the app writes may have.
  static int decimalsToType(BuildContext context) =>
      _moneyInForce(context).decimals;

  /// The money named for this part of the page, or that of the market the app works in.
  static MarketMoney? _moneyAt(BuildContext context) {
    final String? named = AmountsInWidget.of(context);

    return named == null
        ? MarketMoney.current()
        : _moneyOf(Provider.of<SplashController>(context, listen: false), named);
  }

  static MarketMoney _moneyInForce(BuildContext context) =>
      MarketMoney.current() ??
      _moneyOfThePlatform(
          Provider.of<SplashController>(context, listen: false));

  /// The money the shared currency settings of the config write: the currency
  /// chosen there, with the decimals of that currency. The operator's
  /// `decimal_point_settings` is not asked: it is one number for all of them.
  static MarketMoney _moneyOfThePlatform(SplashController splashProvider) =>
      _moneyOf(splashProvider, splashProvider.myCurrency?.code ?? '');

  static MarketMoney _moneyOf(
          SplashController splashProvider, String currencyCode) =>
      MarketMoney.forCurrency(currencyCode,
          decimals: splashProvider.configModel
              ?.currencyDecimals[currencyCode.trim().toUpperCase()]);

  /// [amount] at the rate of the currency chosen in the config, or as it is where
  /// the platform keeps one currency only.
  static double _inTheMoneyOfThePlatform(
          SplashController splashProvider, double amount) =>
      splashProvider.configModel?.currencyModel == 'single_currency'
          ? amount
          : amount *
              splashProvider.myCurrency!.exchangeRate! *
              (1 / splashProvider.usdCurrency!.exchangeRate!);

  static bool _isTheMarkOnTheRight(SplashController splashProvider) =>
      splashProvider.configModel!.currencySymbolPosition == 'right';

  static String _withTheMarkOfThePlatform(
      BuildContext context, SplashController splashProvider, String digits) {
    final String mark = splashProvider.myCurrency!.symbol ?? '';
    final String? language = AmountInWords.languageOf(context);
    final String? written = AmountInWords.besideItsMark(
        AmountInWords.figure(digits, language: language),
        mark: mark,
        language: language);
    if (written != null) return written;

    // A mark of letters stands apart from the digits, as it does in the money of a market.
    final String space = RegExp(r'^[A-Za-z]{3}$').hasMatch(mark) ? ' ' : '';

    return _isTheMarkOnTheRight(splashProvider)
        ? '$digits$space$mark'
        : '$mark$space$digits';
  }

  /// A count in short form: how many reviews a product has. An amount of money
  /// is never shortened.
  static String longToShortPrice(double amount,
      {bool withDecimalPoint = true}) {
    int decimalPoint = withDecimalPoint ? 2 : 0;

    if (amount.abs() >= 1e12) {
      return '${(amount / 1e12).toStringAsFixed(decimalPoint)}T';
    } else if (amount.abs() >= 1e9) {
      return '${(amount / 1e9).toStringAsFixed(decimalPoint)}B';
    } else if (amount.abs() >= 1e6) {
      return '${(amount / 1e6).toStringAsFixed(decimalPoint)}M';
    } else {
      return amount.toStringAsFixed(decimalPoint);
    }
  }
}
