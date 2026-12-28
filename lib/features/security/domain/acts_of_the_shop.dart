import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/app_localization.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What was done in a shop, in the words of the reader and with its picture. An act the app has no words
/// for is said by what it is about: its name in the record of the server is for programs.
abstract final class ActsOfTheShop {
  static const Map<String, (String about, IconData icon)> _kinds =
      <String, (String, IconData)>{
    'seller.staff': ('act_on_the_team', Icons.groups_2_outlined),
    'seller.signed_out': ('act_on_a_sign_in', Icons.logout_rounded),
    'seller.role': ('act_on_the_team', Icons.badge_outlined),
    'seller.api_key': ('act_on_a_connection', Icons.key_rounded),
    'seller.webhook': ('act_on_a_connection', Icons.webhook_rounded),
    'seller.automation': ('act_on_the_rules', Icons.bolt_outlined),
    'seller.listing': ('act_on_a_product', Icons.shopping_basket_outlined),
    'seller.pricing': ('act_on_prices', Icons.sell_outlined),
    'seller.bulk': ('act_on_a_product', Icons.shopping_basket_outlined),
    'seller.bank': ('act_on_money', Icons.account_balance_outlined),
    'seller.withdrawal': ('act_on_money', Icons.payments_outlined),
    'seller.kyc': ('act_on_papers', Icons.verified_user_outlined),
    'seller.brand': ('act_on_papers', Icons.verified_user_outlined),
    'seller_market_scope': ('act_on_the_team', Icons.public_rounded),
    'integration': ('act_on_a_connection', Icons.webhook_rounded),
    'auth': ('act_on_a_sign_in', Icons.key_outlined),
    'session': ('act_on_a_sign_in', Icons.key_outlined),
    'mfa': ('act_on_a_sign_in', Icons.key_outlined),
    'access': ('act_on_a_sign_in', Icons.key_outlined),
    'order': ('act_on_an_order', Icons.description_outlined),
    'returns': ('act_on_an_order', Icons.description_outlined),
    'fulfilment': ('act_on_an_order', Icons.local_shipping_outlined),
    'shipping': ('act_on_an_order', Icons.local_shipping_outlined),
    'product': ('act_on_a_product', Icons.shopping_basket_outlined),
    'catalog': ('act_on_a_product', Icons.shopping_basket_outlined),
    'inventory': ('act_on_a_product', Icons.shopping_basket_outlined),
    'payout': ('act_on_money', Icons.payments_outlined),
    'settlement': ('act_on_money', Icons.payments_outlined),
    'marketplace': ('act_on_papers', Icons.verified_user_outlined),
  };

  static (String, IconData) _kindOf(String act) => _kinds.entries
      .firstWhere(
          (MapEntry<String, (String, IconData)> kind) =>
              act.startsWith(kind.key),
          orElse: () => const MapEntry<String, (String, IconData)>(
              '', ('act_in_the_shop', Icons.storefront_outlined)))
      .value;

  static IconData iconOf(String act) => _kindOf(act).$2;

  static String nameOf(BuildContext context, String act) =>
      AppLocalization.of(context)?.hasKey(act) ?? false
          ? getTranslated(act, context)!
          : getTranslated(_kindOf(act).$1, context)!;
}
