import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_overview_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_sales_models.dart';

/// What was ordered and sold over a window, as lines to be drawn beside the same time before it
/// (`GET /figures`). A server that does not know the route yet leaves the overview as it was.
///
/// In every line null is a day that has not come yet, which is not a zero.
class PlatformTrends {
  final PlatformWindowModel window;
  final PlatformTrendWords words;

  /// Of every market asked for together, added up by the server.
  final PlatformOrdersTrend orders;
  final List<PlatformMarketTrend> markets;

  const PlatformTrends(
      {required this.window,
      required this.words,
      required this.orders,
      required this.markets});

  factory PlatformTrends.fromJson(Map<String, dynamic> json) => PlatformTrends(
        window: PlatformWindowModel.fromJson(PlatformJson.map(json['window'])),
        words: PlatformTrendWords.fromJson(PlatformJson.map(json['period'])),
        orders: PlatformOrdersTrend.fromJson(PlatformJson.map(json['orders'])),
        markets: PlatformJson.maps(json['markets'])
            .map(PlatformMarketTrend.fromJson)
            .toList(),
      );

  PlatformMarketTrend? marketOf(String code) {
    for (final PlatformMarketTrend trend in markets) {
      if (trend.market == code) return trend;
    }
    return null;
  }
}

/// The words of the window and of its days, as the server writes them for its reader.
class PlatformTrendWords {
  final String? period;
  final String? before;

  /// The name of every place of a line, short enough to stand under it, and in full.
  final List<String> marks;
  final List<String> days;

  const PlatformTrendWords(
      {this.period,
      this.before,
      this.marks = const <String>[],
      this.days = const <String>[]});

  factory PlatformTrendWords.fromJson(Map<String, dynamic> json) =>
      PlatformTrendWords(
        period: PlatformJson.string(json['words']),
        before: PlatformJson.string(json['before']),
        marks: PlatformJson.strings(json['marks']),
        days: PlatformJson.strings(json['long_labels']),
      );
}

class PlatformMarketTrend {
  final String market;
  final PlatformOrdersTrend orders;

  /// One for each currency and company that sold. Two of them are never added.
  final List<PlatformSalesTrend> sales;

  const PlatformMarketTrend(
      {required this.market, required this.orders, required this.sales});

  factory PlatformMarketTrend.fromJson(Map<String, dynamic> json) =>
      PlatformMarketTrend(
        market: PlatformJson.string(json['market']) ?? '',
        orders: PlatformOrdersTrend.fromJson(PlatformJson.map(json['orders'])),
        sales: PlatformJson.maps(json['sales'])
            .map(PlatformSalesTrend.fromJson)
            .toList(),
      );
}

class PlatformOrdersTrend {
  final int count;

  /// In whole percent. Null where there was nothing to be held against.
  final int? change;
  final List<int?> perDay;
  final List<int?> perDayBefore;

  const PlatformOrdersTrend(
      {required this.count,
      this.change,
      this.perDay = const <int?>[],
      this.perDayBefore = const <int?>[]});

  factory PlatformOrdersTrend.fromJson(Map<String, dynamic> json) =>
      PlatformOrdersTrend(
        count: PlatformJson.count(json['value']),
        change: PlatformJson.percent(json['change']),
        perDay: PlatformJson.list(json['series'])
            .map(PlatformJson.integer)
            .toList(),
        perDayBefore: PlatformJson.list(json['series_before'])
            .map(PlatformJson.integer)
            .toList(),
      );
}

class PlatformSalesTrend {
  final String currency;
  final String? legalEntity;
  final int orders;

  /// The amounts as the server writes them: what was sold, what an order was worth, and what of it went back, where
  /// anything did.
  final PlatformMoney sold;
  final PlatformMoney average;
  final PlatformMoney back;
  final int? change;

  /// How high each day stands, in thousandths of the highest. A line to be drawn, and never an amount.
  final List<int?> heights;

  const PlatformSalesTrend({
    required this.currency,
    required this.orders,
    this.legalEntity,
    this.sold,
    this.average,
    this.back,
    this.change,
    this.heights = const <int?>[],
  });

  factory PlatformSalesTrend.fromJson(Map<String, dynamic> json) =>
      PlatformSalesTrend(
        currency: PlatformJson.string(json['currency']) ?? '',
        legalEntity: PlatformJson.string(json['legal_entity']),
        orders: PlatformJson.count(json['orders']),
        sold: PlatformJson.string(json['text']),
        average: PlatformJson.string(json['average_text']),
        back: json['back'] == 0 ? null : PlatformJson.string(json['back_text']),
        change: PlatformJson.percent(json['change']),
        heights: PlatformJson.heights(json['series']),
      );
}
