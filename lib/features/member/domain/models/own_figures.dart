import 'package:syriacosmeticsmanger/features/member/domain/models/own_page.dart';
import 'package:syriacosmeticsmanger/helper/number_of.dart';

/// Why a figure is told or not.
enum OwnFigureIs {
  counted,

  /// Too small to be told: somebody could be recognised by it.
  few,

  /// Left out, because it would tell another one that is too small.
  kept,
  uncounted;

  static OwnFigureIs of(Object? wire) =>
      values.firstWhere((OwnFigureIs one) => one.name == wire,
          orElse: () => uncounted);
}

class OwnFigure {
  OwnFigure.fromJson(Map<String, dynamic> json)
      : state = OwnFigureIs.of(json['is']),
        count = intOf(json['count']);

  final OwnFigureIs state;
  final int? count;
}

/// Money in the currency the server names. Two of them are never added.
class OwnAmount {
  const OwnAmount({required this.amount, required this.currency});

  OwnAmount.fromJson(Map<String, dynamic> json)
      : amount = doubleOf(json['amount']) ?? 0,
        currency = '${json['currency'] ?? ''}';

  final double amount;
  final String currency;
}

class OwnLink {
  OwnLink.fromJson(Map<String, dynamic> json)
      : id = intOf(json['id']) ?? 0,
        name = '${json['name'] ?? ''}',
        address = '${json['address'] ?? ''}',
        isActive = flagOf(json['is_active']) ?? false,
        openings = OwnFigure.fromJson(mapOf(json['openings'])),
        orders = OwnFigure.fromJson(mapOf(json['orders']));

  final int id;
  final String name;
  final String address;
  final bool isActive;
  final OwnFigure openings;
  final OwnFigure orders;
}

class OwnCoupon {
  OwnCoupon.fromJson(Map<String, dynamic> json)
      : code = '${json['code'] ?? ''}',
        validUntil = dayOf(json['valid_until']),
        orders = OwnFigure.fromJson(mapOf(json['orders']));

  final String code;
  final DateTime? validUntil;
  final OwnFigure orders;
}

/// The pages a new link may open, under what kind of page they are.
class OwnLinkChoices {
  OwnLinkChoices.fromJson(Map<String, dynamic> json)
      : name = '${json['name'] ?? ''}',
        pages = <String, String>{
          for (final Map<String, dynamic> page
              in listOf(json['pages']).map(mapOf))
            '${page['value']}': '${page['name']}',
        };

  final String name;
  final Map<String, String> pages;
}

/// Links and codes, with what came of them. Counts only: who ordered is never told.
class OwnLinks {
  OwnLinks.fromJson(Map<String, dynamic> json)
      : days = intOf(json['days']) ?? 30,
        periods = <int>[
          for (final Object? days in listOf(json['periods'])) intOf(days) ?? 0
        ],
        least = intOf(json['least']) ?? 0,
        since = dayOf(json['since']),
        orders = OwnFigure.fromJson(mapOf(json['orders'])),
        openings = OwnFigure.fromJson(mapOf(json['openings'])),
        sales = <OwnAmount>[
          for (final Object? sale in listOf(json['sales']))
            OwnAmount.fromJson(mapOf(sale))
        ],
        links = <OwnLink>[
          for (final Object? link in listOf(json['links']))
            OwnLink.fromJson(mapOf(link))
        ],
        coupons = <OwnCoupon>[
          for (final Object? coupon in listOf(json['coupons']))
            OwnCoupon.fromJson(mapOf(coupon))
        ],
        choices = <OwnLinkChoices>[
          for (final Object? choice in listOf(json['choices']))
            OwnLinkChoices.fromJson(mapOf(choice))
        ];

  final int days;
  final List<int> periods;

  /// The smallest count that is told.
  final int least;
  final DateTime? since;
  final OwnFigure orders;
  final OwnFigure openings;
  final List<OwnAmount> sales;
  final List<OwnLink> links;
  final List<OwnCoupon> coupons;
  final List<OwnLinkChoices> choices;
}

/// What stands to a member in one currency.
class OwnSum {
  OwnSum.fromJson(Map<String, dynamic> json)
      : currency = '${json['currency'] ?? ''}',
        expected = doubleOf(json['expected']) ?? 0,
        approved = doubleOf(json['approved']),
        paid = doubleOf(json['paid']);

  final String currency;
  final double expected;

  /// Nothing while the shop only tries it out: then nothing is owed.
  final double? approved;
  final double? paid;
}

class OwnEarning {
  OwnEarning.fromJson(Map<String, dynamic> json)
      : product = '${json['product'] ?? ''}',
        month = dayOf('${json['month'] ?? ''}-01'),
        amount = OwnAmount.fromJson(json),
        state = '${json['state'] ?? ''}',
        isApproved = flagOf(json['is_approved']) ?? false,
        isLost = flagOf(json['is_lost']) ?? false;

  final String product;
  final DateTime? month;
  final OwnAmount amount;
  final String state;
  final bool isApproved;
  final bool isLost;
}

class OwnPayment {
  OwnPayment.fromJson(Map<String, dynamic> json)
      : reference = '${json['reference'] ?? ''}',
        paidOn = dayOf(json['paid_on']),
        amount = OwnAmount.fromJson(json);

  final String reference;
  final DateTime? paidOn;
  final OwnAmount amount;
}

/// The commission of a member: what is expected, approved and paid, one page of the lines at a time.
class OwnEarnings {
  OwnEarnings.fromJson(Map<String, dynamic> json,
      {List<OwnEarning> before = const <OwnEarning>[]})
      : isTrial = flagOf(json['is_trial']) ?? false,
        sums = <OwnSum>[
          for (final Object? sum in listOf(json['sums']))
            OwnSum.fromJson(mapOf(sum))
        ],
        page = intOf(json['page']) ?? 1,
        lastPage = intOf(json['last_page']) ?? 1,
        lines = <OwnEarning>[
          ...before,
          for (final Object? line in listOf(json['lines']))
            OwnEarning.fromJson(mapOf(line))
        ],
        payments = <OwnPayment>[
          for (final Object? payment in listOf(json['payments']))
            OwnPayment.fromJson(mapOf(payment))
        ];

  final bool isTrial;
  final List<OwnSum> sums;
  final int page;
  final int lastPage;
  final List<OwnEarning> lines;
  final List<OwnPayment> payments;
}
