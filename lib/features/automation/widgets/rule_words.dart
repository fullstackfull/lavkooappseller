import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What a rule is set to and what it changed, in the words of the shop instead of the names of columns.
abstract final class RuleWords {
  /// What it watches in figures, and in which part of the catalogue.
  static List<String> ofTrigger(
          BuildContext context, Map<String, dynamic> settings,
          {required bool isNarrowed}) =>
      <String>[
        for (final String setting in const <String>['threshold', 'days'])
          if (settings[setting] != null)
            '${getTranslated('setting_$setting', context)}: ${settings[setting]}',
        getTranslated(
            isNarrowed ? 'limited_to_part_of_the_catalogue' : 'whole_catalogue',
            context)!,
      ];

  /// How much it takes off a price, and how far down the price may go. An amount stands without a
  /// currency: the rule is one for every product, whatever each is sold in.
  static List<String> ofAction(
          BuildContext context, Map<String, dynamic> settings) =>
      <String>[
        if (settings['discount_value'] != null)
          '${getTranslated('setting_discount_value', context)}: ${_plain(settings['discount_value'])}'
              '${settings['discount_type'] == 'percent' ? ' %' : ''}',
        if (settings['min_price_after_discount'] != null)
          '${getTranslated('setting_min_price_after_discount', context)}: '
              '${_plain(settings['min_price_after_discount'])}',
      ];

  static String _plain(Object? value) {
    final double? figure = double.tryParse('$value');

    return figure == null ? '$value' : plainNumber(figure);
  }

  /// What a rule changed: whether the product is shown, or the discount it carries.
  static String ofChange(BuildContext context, Map<String, dynamic> values) {
    if (values.isEmpty) return '—';
    if (values.containsKey('discount')) {
      return _discount(context, values['discount'], values['discount_type']);
    }
    if (values.containsKey('status')) {
      return getTranslated(
          '${values['status']}' == '1'
              ? 'shown_in_the_shop'
              : 'hidden_from_the_shop',
          context)!;
    }

    return values.values.join(', ');
  }

  static String _discount(BuildContext context, Object? value, Object? type) {
    final double discount = double.tryParse('$value') ?? 0;
    if (discount == 0) return getTranslated('without_a_discount', context)!;

    return type == 'percent'
        ? '${plainNumber(discount)} %'
        : PriceConverter.convertPrice(context, discount);
  }
}
