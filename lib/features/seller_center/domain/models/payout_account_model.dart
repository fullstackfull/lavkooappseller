import 'package:flutter/widgets.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';

/// One balance of the shop: the money one company owes it in one currency. A payout is asked for from one of them, and a shop
/// that sells in one market has one.
class PayoutAccountModel {
  const PayoutAccountModel(
      {required this.key,
      required this.currency,
      this.company,
      this.market,
      this.withdrawable = 0,
      this.inCoolingPeriod,
      this.payoutEligible});

  /// What a request for a payout names the balance with.
  final String key;
  final String currency;
  final String? company;
  final String? market;

  /// In [currency], and never converted to the one the seller reads other amounts in.
  final double withdrawable;

  /// Whether the bank account of this balance has just been changed, and whether its papers allow a payout. Null where the
  /// server says one answer for the whole shop.
  final bool? inCoolingPeriod;
  final bool? payoutEligible;

  static List<PayoutAccountModel> listFrom(dynamic value) => value is List
      ? value
          .whereType<Map>()
          .map((Map<dynamic, dynamic> row) =>
              PayoutAccountModel.fromJson(Map<String, dynamic>.from(row)))
          .where((PayoutAccountModel account) => account.key.isNotEmpty)
          .toList()
      : const <PayoutAccountModel>[];

  factory PayoutAccountModel.fromJson(Map<String, dynamic> json) =>
      PayoutAccountModel(
        key: json['key']?.toString() ?? '',
        currency: json['currency']?.toString() ?? '',
        company: json['company']?.toString(),
        market: json['market']?.toString(),
        withdrawable: double.tryParse('${json['withdrawable']}') ?? 0,
        inCoolingPeriod: json['in_cooling_period'] as bool?,
        payoutEligible: json['payout_eligible'] as bool?,
      );

  MarketMoney get money => MarketMoney.forCurrency(currency);

  /// What may be asked for, cut and not rounded: a ceiling is never shown higher than it is.
  String get ceiling => money.amountText(withdrawable, truncate: true);

  String ceilingIn(BuildContext context) =>
      PriceConverter.amountOfBalance(context, withdrawable, <String>[currency],
          truncate: true);

  /// The market and the company that owes the money, as far as the server names them.
  String nameIn(BuildContext context) => <String?>[
        MarketNames.ofCode(market, context),
        company
      ].whereType<String>().where((String part) => part.isNotEmpty).join(' — ');
}
