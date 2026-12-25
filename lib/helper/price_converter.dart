import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';

/// The formatter of every amount the app shows. A function that is given the [ProductMoney] of the product an amount belongs to writes it in
/// that money; without one it asks which market the app works in.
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

    bool singleCurrency =
        splashProvider.configModel?.currencyModel == 'single_currency';

    bool inRight = Provider.of<SplashController>(context, listen: false)
            .configModel!
            .currencySymbolPosition ==
        'right';

    final market = money == null ? MarketMoney.current() : money.market;
    if (market != null) {
      return market.amountWithCurrency(price!, markOnRight: inRight);
    }

    final decimal = splashProvider.configModel?.decimalPointSettings ?? 1;

    double finalPrice = singleCurrency
        ? price!
        : price! *
            splashProvider.myCurrency!.exchangeRate! *
            (1 / splashProvider.usdCurrency!.exchangeRate!);

    final mod = pow(10.0, decimal);
    finalPrice = (finalPrice * mod).roundToDouble() / mod;

    final formatted = finalPrice.toStringAsFixed(decimal).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );

    return '${inRight ? '' : splashProvider.myCurrency!.symbol}'
        '$formatted'
        '${inRight ? splashProvider.myCurrency!.symbol : ''}';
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

    bool singleCurrency =
        splashProvider.configModel?.currencyModel == 'single_currency';

    bool inRight = Provider.of<SplashController>(context, listen: false)
            .configModel!
            .currencySymbolPosition ==
        'right';

    final market = MarketMoney.current();
    if (market != null) {
      return market.amountWithCurrency(price!,
          markOnRight: inRight, truncate: true);
    }

    final decimal = splashProvider.configModel?.decimalPointSettings ?? 1;

    double finalPrice = singleCurrency
        ? price!
        : price! *
            splashProvider.myCurrency!.exchangeRate! *
            (1 / splashProvider.usdCurrency!.exchangeRate!);

    final mod = pow(10.0, decimal);
    finalPrice = (finalPrice * mod).truncateToDouble() / mod;

    final formatted = finalPrice.toStringAsFixed(decimal).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );

    return '${inRight ? '' : splashProvider.myCurrency!.symbol}'
        '$formatted'
        '${inRight ? splashProvider.myCurrency!.symbol : ''}';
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

    final market = money == null ? MarketMoney.current() : money.market;
    if (market != null) {
      return market.amountText(price!);
    }

    bool singleCurrency =
        splashProvider.configModel?.currencyModel == 'single_currency';
    final decimal = splashProvider.configModel?.decimalPointSettings ?? 1;

    double finalPrice = singleCurrency
        ? price!
        : price! *
            splashProvider.myCurrency!.exchangeRate! *
            (1 / splashProvider.usdCurrency!.exchangeRate!);

    final mod = pow(10.0, decimal);
    finalPrice = (finalPrice * mod).roundToDouble() / mod;

    return finalPrice.toStringAsFixed(decimal);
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

    bool singleCurrency =
        splashProvider.configModel?.currencyModel == 'single_currency';
    final decimal = splashProvider.configModel?.decimalPointSettings ?? 1;

    double finalPrice = singleCurrency
        ? price!
        : price! *
            splashProvider.myCurrency!.exchangeRate! *
            (1 / splashProvider.usdCurrency!.exchangeRate!);

    final mod = pow(10.0, decimal);
    finalPrice = (finalPrice * mod).truncateToDouble() / mod;

    return finalPrice.toStringAsFixed(decimal);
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
    final market = money == null ? MarketMoney.current() : money.market;
    if (market != null) {
      return double.parse(market.amountText(amount));
    }
    return double.parse((amount *
            splashProvider.myCurrency!.exchangeRate! *
            (1 / splashProvider.usdCurrency!.exchangeRate!))
        .toStringAsFixed(splashProvider.configModel!.decimalPointSettings!));
  }

  static String percentageCalculation(BuildContext context, double? price,
      double? discount, String? discountType) {
    return '-${(discountType == 'percent' || discountType == 'percentage') ? '${discount == discount?.roundToDouble() ? discount?.toInt() : discount} %' : convertPrice(context, discount)}';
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

    return market?.amountText(discount) ?? discount.toStringAsFixed(2);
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
      return '${market.currencyCode} ${market.amountText(discount)}';
    }
    return '${splashProvider.myCurrency!.symbol} ${discount.toStringAsFixed(2)}';
  }

  static String currencyMark(BuildContext context, {ProductMoney? money}) {
    final market = money == null ? MarketMoney.current() : money.market;
    if (market != null) {
      return market.currencyCode;
    }
    return Provider.of<SplashController>(context, listen: false)
        .myCurrency!
        .symbol!;
  }

  static String getUnitCurrency(BuildContext context, double? price) {
    bool singleCurrency = Provider.of<SplashController>(context, listen: false)
            .configModel!
            .currencyModel ==
        'single_currency';
    bool inRight = Provider.of<SplashController>(context, listen: false)
            .configModel!
            .currencySymbolPosition ==
        'right';

    final market = MarketMoney.current();
    if (market != null) {
      return market.amountWithCurrency(price!, markOnRight: inRight);
    }

    return '${inRight ? '' : Provider.of<SplashController>(context, listen: false).myCurrency!.symbol}'
        '${(singleCurrency ? price : price!)!.toStringAsFixed(Provider.of<SplashController>(context, listen: false).configModel!.decimalPointSettings ?? 1).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}'
        '${inRight ? Provider.of<SplashController>(context, listen: false).myCurrency!.symbol : ''}';
  }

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
