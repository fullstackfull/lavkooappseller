import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Says of a matter that waits what it is about and how it stands, in the language of the reader.
///
/// The server keeps its facts beside one sentence, in the language that was read on the day the matter
/// was found. Where the facts are enough, or the sentence is one that is known, it is said anew here;
/// every other sentence is shown as it came.
class InsightWords {
  const InsightWords(
      {required this.type,
      required this.body,
      required this.facts,
      this.metric});

  final String type;
  final String? body;
  final Map<String, dynamic> facts;
  final double? metric;

  static final RegExp _quoted = RegExp('^["«](.+?)["»]');
  static final RegExp _brand = RegExp(r'^(.+?) covers (\d+) of your listings');
  static final RegExp _unsold = RegExp(
      r'^(\d+) products have not sold in \d+ days(?:, holding (.+) in stock)?');
  static final RegExp _uncredited =
      RegExp(r'have no earning recorded — (.+) is uncredited');

  /// The order, the article, the brand: what a hand is laid on.
  String about(BuildContext context) {
    final Object? order = facts['order_id'];
    if (order != null) {
      return '${getTranslated('order', context)} \u2066#$order\u2069';
    }
    final Object? orders = facts['order_ids'];
    if (_found(_unsold, 1) case final String products) {
      return Counted.products.inWords(context, int.parse(products));
    }
    if (_found(_uncredited, 1) != null && orders is List) {
      return Counted.orders.inWords(context, orders.length);
    }
    return _found(_quoted, 1) ??
        _found(_brand, 1) ??
        lavkooQuotesApart(body ?? '');
  }

  /// How late, how long, how much of it: nothing where [about] has said it all.
  String? state(BuildContext context) => switch (type) {
        'ORDER_SLA' => _promised(context),
        'ORDER_STUCK' => _stuck(context),
        'RETURNS_RISK' when metric != null =>
          _said(context, 'waits_for', DayNames.span(context, metric!)),
        'LISTING_QUALITY' when metric != null =>
          '${getTranslated('listing_score', context)} \u2066${metric!.round()}/100\u2069',
        'INVENTORY_RISK' when (metric ?? 0) > 0 => _left(context),
        _ => _ofTheSentence(context),
      };

  String? _found(RegExp sentence, int part) =>
      sentence.firstMatch(body ?? '')?.group(part);

  String? _promised(BuildContext context) {
    final double? left = double.tryParse('${facts['hours_left']}') ?? metric;
    if (left == null) return null;
    return _said(context, left < 0 ? 'late_by' : 'time_left_of',
        DayNames.span(context, left));
  }

  String? _stuck(BuildContext context) {
    final double? hours = double.tryParse('${facts['hours_in_status']}');
    if (hours == null) return null;
    final String status = '${facts['status']}';
    return _said(context, 'status_since', DayNames.span(context, hours))
        .replaceFirst('{status}', getTranslated(status, context) ?? status);
  }

  /// How many pieces are left, and for how long they last where that is known.
  String _left(BuildContext context) {
    final double? days = double.tryParse('${facts['days_of_supply']}');
    return <String>[
      '${getTranslated('stock', context)} ${metric!.round()}',
      if (days != null)
        _said(
            context, 'lasts_for', Counted.days.inWords(context, days.round())),
    ].join('\n');
  }

  String? _ofTheSentence(BuildContext context) {
    if (_found(_brand, 2) case final String products) {
      return Counted.products.inWords(context, int.parse(products));
    }
    if (_found(_unsold, 2) case final String held) {
      return _said(context, 'worth_in_all', '\u2066$held\u2069');
    }
    final String? open = _found(_uncredited, 1);
    return open == null
        ? null
        : _said(context, 'not_credited_yet', '\u2066$open\u2069');
  }

  String _said(BuildContext context, String sentence, String span) =>
      getTranslated(sentence, context)!.replaceFirst('{span}', span);
}
