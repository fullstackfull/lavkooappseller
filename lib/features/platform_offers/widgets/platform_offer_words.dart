import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_offers/domain/models/platform_offer_models.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The offers of the platform in the words of the seller, the same on every page that names them.
abstract final class PlatformOfferWords {
  static String nameOf(BuildContext context, PlatformOfferModel offer) =>
      offer.title ?? offer.code ?? kindOf(context, isASet: offer.isASet);

  static String kindOf(BuildContext context, {required bool isASet}) =>
      getTranslated(isASet ? 'a_set_of_products' : 'coupon', context) ?? '';

  static String shareOf(BuildContext context, double percent) => _with(context,
      'your_shop_is_asked_for_a_part_of_the_discount', plainNumber(percent));

  static String ofEachHundred(BuildContext context, double amount) =>
      _with(context, 'that_is_out_of_every_100_sold', plainNumber(amount));

  /// Null for an offer with neither a first day nor a last one.
  static String? validityOf(BuildContext context, PlatformOfferModel offer) {
    final String from = DayNames.day(context, offer.terms.starts);
    final String to = DayNames.day(context, offer.terms.ends);
    if (from.isEmpty && to.isEmpty) return null;
    if (to.isEmpty) return '${getTranslated('from', context)} $from';
    if (from.isEmpty) return '${getTranslated('until', context)} $to';

    return '$from – $to';
  }

  /// "Sara (owner), 3 December 2026, 3:40 PM, in the seller app"; without the day where that stands beside it.
  static String whoAnswered(BuildContext context, OfferAnswerModel answer,
      {bool isWithTheDay = true}) {
    final String role = getTranslated(
            answer.byType == 'seller' ? 'owner' : 'a_staff_member', context) ??
        '';

    return listed(context, <String?>[
      answer.by == null ? role : '${answer.by} ($role)',
      isWithTheDay
          ? DayNames.dayAndHour(context, answer.at)
          : DayNames.hour(context, answer.at),
      if (answer.through != null)
        getTranslated('through_${answer.through}', context),
    ]);
  }

  static String _with(BuildContext context, String key, String number) =>
      (getTranslated(key, context) ?? '').replaceAll('{number}', number);
}
