/// One line in the seller's account.
///
/// `balanceAfter` is what the ledger recorded when it wrote the line, not a
/// figure the app adds up. That distinction matters: a running balance
/// recomputed from a filtered list would be a prettier number that never
/// existed.
class StatementEntryModel {
  final int id;
  final String entryType;
  final double credit;
  final double debit;
  final double balanceAfter;
  final String? status;
  final String? availableAt;
  final String? description;

  /// Backwards: the order that earned it.
  final int? orderId;

  /// Forwards: what took it out.
  final String? payoutReference;
  final String? settlementReference;

  final String? createdAt;

  /// Named by the server for an account of more than one currency.
  final String? currencyCode;

  const StatementEntryModel({
    required this.id,
    this.entryType = '',
    this.credit = 0,
    this.debit = 0,
    this.balanceAfter = 0,
    this.status,
    this.availableAt,
    this.description,
    this.orderId,
    this.payoutReference,
    this.settlementReference,
    this.createdAt,
    this.currencyCode,
  });

  factory StatementEntryModel.fromJson(Map<String, dynamic> json) => StatementEntryModel(
        id: _int(json['id']) ?? 0,
        entryType: json['entry_type']?.toString() ?? '',
        credit: _double(json['credit']) ?? 0,
        debit: _double(json['debit']) ?? 0,
        balanceAfter: _double(json['balance_after']) ?? 0,
        status: json['status']?.toString(),
        availableAt: json['available_at']?.toString(),
        description: json['description']?.toString(),
        orderId: _int(json['order_id']),
        payoutReference: json['payout_reference']?.toString(),
        settlementReference: json['settlement_reference']?.toString(),
        createdAt: json['created_at']?.toString(),
        currencyCode: json['currency_code']?.toString(),
      );

  bool get isCredit => credit > 0;

  /// Money still inside the return window: recorded, but not yet drawable.
  bool get isPending => status == 'pending';

  static int? _int(dynamic value) => value is int ? value : int.tryParse(value?.toString() ?? '');

  static double? _double(dynamic value) =>
      value == null ? null : (value is num ? value.toDouble() : double.tryParse(value.toString()));
}

/// One currency's own figures, when the account holds more than one.
///
/// A seller selling in Riyadh and Dubai has riyals and dirhams in one ledger,
/// and the server will not add them: it answers each currency's real figures
/// and says why there is no single total. This is one of those groups.
class StatementCurrencyFiguresModel {
  final String currencyCode;
  final Map<String, double> figures;

  const StatementCurrencyFiguresModel({this.currencyCode = '', this.figures = const <String, double>{}});

  factory StatementCurrencyFiguresModel.fromJson(Map<String, dynamic> json) {
    final Map<String, double> figures = <String, double>{};

    json.forEach((String key, dynamic value) {
      if (key == 'currency_code') return;
      final double? figure = StatementEntryModel._double(value);
      if (figure != null) figures[key] = figure;
    });

    return StatementCurrencyFiguresModel(
      currencyCode: json['currency_code']?.toString() ?? '',
      figures: figures,
    );
  }

  double? operator [](String name) => figures[name];
}

/// What the filtered range adds up to, and what the account holds.
///
/// The two are deliberately different scopes: the range follows the filter, the
/// buckets never do. "Available, of last week's entries" is not a number anyone
/// wants to read.
///
/// **Every combined figure is nullable, and null is not zero.** Where the ledger
/// holds two currencies the server refuses the single total — a sum of riyals and
/// dirhams is not money — and answers the per-currency figures with a reason.
/// Reading those nulls as `0` put "withdrawable 0.00" on the screen of a seller
/// who had money in two currencies, with nothing to say why, and a zero looks
/// authoritative in a way a blank does not. The types carry the distinction now
/// so a reader has to decide what to draw.
class StatementSummaryModel {
  final String? currency;
  final int rangeEntries;
  final double? rangeCredits;
  final double? rangeDebits;
  final double? rangeNet;

  final double? pending;
  final double? available;
  final double? reserved;
  final double? paid;
  final double? balance;
  final double? withdrawable;

  /// Why there is no one figure, as a language key, or null when there is one.
  final String? totalsRefusedBecause;

  /// The range in each currency it holds, and the account's buckets in each.
  /// Both empty while there is one currency, which is when the combined figures
  /// above are the answer.
  final List<StatementCurrencyFiguresModel> rangeByCurrency;
  final List<StatementCurrencyFiguresModel> bucketsByCurrency;

  const StatementSummaryModel({
    this.currency,
    this.rangeEntries = 0,
    this.rangeCredits,
    this.rangeDebits,
    this.rangeNet,
    this.pending,
    this.available,
    this.reserved,
    this.paid,
    this.balance,
    this.withdrawable,
    this.totalsRefusedBecause,
    this.rangeByCurrency = const <StatementCurrencyFiguresModel>[],
    this.bucketsByCurrency = const <StatementCurrencyFiguresModel>[],
  });

  /// Whether the server declined to produce one figure, so the per-currency
  /// groups are what there is to show.
  bool get totalsRefused => totalsRefusedBecause != null;

  factory StatementSummaryModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> range =
        json['range'] is Map ? Map<String, dynamic>.from(json['range'] as Map) : <String, dynamic>{};
    final Map<String, dynamic> buckets =
        json['buckets'] is Map ? Map<String, dynamic>.from(json['buckets'] as Map) : <String, dynamic>{};

    return StatementSummaryModel(
      currency: json['currency']?.toString(),
      rangeEntries: StatementEntryModel._int(range['entries']) ?? 0,
      rangeCredits: StatementEntryModel._double(range['credits']),
      rangeDebits: StatementEntryModel._double(range['debits']),
      rangeNet: StatementEntryModel._double(range['net']),
      pending: StatementEntryModel._double(buckets['pending']),
      available: StatementEntryModel._double(buckets['available']),
      reserved: StatementEntryModel._double(buckets['reserved']),
      paid: StatementEntryModel._double(buckets['paid']),
      balance: StatementEntryModel._double(buckets['balance']),
      withdrawable: StatementEntryModel._double(json['withdrawable']),
      totalsRefusedBecause: json['totals_refused_because']?.toString(),
      rangeByCurrency: _figures(json['range_by_currency']),
      bucketsByCurrency: _figures(json['buckets_by_currency']),
    );
  }

  static List<StatementCurrencyFiguresModel> _figures(dynamic value) => value is List
      ? value
          .whereType<Map>()
          .map((row) => StatementCurrencyFiguresModel.fromJson(Map<String, dynamic>.from(row)))
          .toList()
      : const <StatementCurrencyFiguresModel>[];
}

class StatementModel {
  final int totalSize;
  final List<String> entryTypes;
  final List<String> statuses;
  final StatementSummaryModel summary;
  final List<StatementEntryModel> entries;

  const StatementModel({
    this.totalSize = 0,
    this.entryTypes = const <String>[],
    this.statuses = const <String>[],
    this.summary = const StatementSummaryModel(),
    this.entries = const <StatementEntryModel>[],
  });

  factory StatementModel.fromJson(Map<String, dynamic> json) => StatementModel(
        totalSize: StatementEntryModel._int(json['total_size']) ?? 0,
        entryTypes: _strings(json['entry_types']),
        statuses: _strings(json['statuses']),
        summary: json['summary'] is Map
            ? StatementSummaryModel.fromJson(Map<String, dynamic>.from(json['summary'] as Map))
            : const StatementSummaryModel(),
        entries: json['entries'] is List
            ? (json['entries'] as List)
                .whereType<Map>()
                .map((row) => StatementEntryModel.fromJson(Map<String, dynamic>.from(row)))
                .toList()
            : const <StatementEntryModel>[],
      );

  /// The same statement with the lines of its next page under those it has. A line that was written
  /// meanwhile pushes the last ones onto that page, so none is taken twice.
  StatementModel followedBy(StatementModel next) {
    final Set<int> known = <int>{for (final StatementEntryModel entry in entries) entry.id};

    return StatementModel(
      totalSize: next.entries.isEmpty ? entries.length : next.totalSize,
      entryTypes: entryTypes,
      statuses: statuses,
      summary: summary,
      entries: <StatementEntryModel>[...entries, ...next.entries.where((StatementEntryModel entry) => !known.contains(entry.id))],
    );
  }

  static List<String> _strings(dynamic value) => value is List
      ? List<String>.from(value.map((entry) => entry.toString()))
      : const <String>[];
}
