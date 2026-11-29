import 'package:syriacosmeticsmanger/data/model/currency_figures.dart';

/// A seller's storefront analytics for one window, as
/// `GET /api/v3/seller/seller-center/analytics` returns it.
class SellerAnalyticsModel {
  final String range;
  final String rangeLabel;
  final List<String> ranges;
  final String? from;
  final String? to;

  /// 'ok', 'not_installed' when the analytics tables are absent, or a reason
  /// the window came back empty ('rollup_never_ran', 'no_traffic', ...).
  final String state;
  final AnalyticsSummaryModel? summary;
  final List<AnalyticsProductModel> products;

  SellerAnalyticsModel({
    this.range = '30d',
    this.rangeLabel = 'last_30_days',
    this.ranges = const [],
    this.from,
    this.to,
    this.state = 'not_installed',
    this.summary,
    this.products = const [],
  });

  bool get hasData => state == 'ok';

  factory SellerAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return SellerAnalyticsModel(
      range: json['range'] ?? '30d',
      rangeLabel: json['range_label'] ?? 'last_30_days',
      ranges: json['ranges'] != null
          ? List<String>.from(json['ranges'].map((range) => '$range'))
          : const [],
      from: json['from'],
      to: json['to'],
      state: json['state'] ?? 'not_installed',
      summary: json['summary'] != null
          ? AnalyticsSummaryModel.fromJson(json['summary'])
          : null,
      products: json['products'] != null
          ? List<AnalyticsProductModel>.from(json['products']
              .map((product) => AnalyticsProductModel.fromJson(product)))
          : const [],
    );
  }
}

/// The window's headline figures.
///
/// **`revenue` is nullable, and null is not zero.** Where the window's sales were taken in more than one currency the server refuses the
/// single figure -- a sum of riyals and dirhams is not money -- and answers each currency's own revenue beside a reason
/// (`AnalyticsReporting::revenueByCurrency`). It was read as `value ?? 0`, so a seller trading in two markets would have been shown
/// **revenue 0.00** with nothing to say why, which is the mistake the payout screen already made and is worse than a wrong sum: a zero
/// looks authoritative where a blank does not. The counts are not nullable, because a sale in Riyadh and a sale in Dubai are two sales.
class AnalyticsSummaryModel {
  final int visitors;
  final int sessions;
  final int productViews;
  final int cartAdds;
  final int orders;
  final double? revenue;

  /// The window's revenue in each currency it was taken in. Empty while there is one currency, which is when [revenue] is the answer.
  final List<CurrencyFiguresModel> revenueByCurrency;

  /// Why there is no one revenue figure, as a language key, or null when there is one.
  final String? revenueRefusedBecause;

  AnalyticsSummaryModel({
    this.visitors = 0,
    this.sessions = 0,
    this.productViews = 0,
    this.cartAdds = 0,
    this.orders = 0,
    this.revenue,
    this.revenueByCurrency = const <CurrencyFiguresModel>[],
    this.revenueRefusedBecause,
  });

  /// Whether the server declined to produce one revenue figure, so [revenueByCurrency] is what there is to show.
  bool get revenueRefused => revenueRefusedBecause != null;

  /// Whether there is one revenue figure to print at all.
  bool get hasRevenueFigure => !revenueRefused && revenue != null;

  factory AnalyticsSummaryModel.fromJson(Map<String, dynamic> json) {
    return AnalyticsSummaryModel(
      visitors: _toInt(json['visitors']),
      sessions: _toInt(json['sessions']),
      productViews: _toInt(json['product_views']),
      cartAdds: _toInt(json['cart_adds']),
      orders: _toInt(json['orders']),
      // Not `?? 0`: a figure the server withheld has to stay withheld all the way to the screen.
      revenue: json['revenue'] == null
          ? null
          : double.tryParse('${json['revenue']}'),
      revenueByCurrency:
          CurrencyFiguresModel.listFrom(json['revenue_by_currency']),
      revenueRefusedBecause: json['revenue_refused_because']?.toString(),
    );
  }

  /// Views that turned into a cart add — the number that tells a seller whether
  /// a product page is doing its job.
  double get cartAddRate => productViews > 0 ? cartAdds / productViews : 0;
}

class AnalyticsProductModel {
  final int? productId;
  final String? name;
  final int events;
  final int visitors;
  final int views;
  final int cartAdds;

  AnalyticsProductModel({
    this.productId,
    this.name,
    this.events = 0,
    this.visitors = 0,
    this.views = 0,
    this.cartAdds = 0,
  });

  factory AnalyticsProductModel.fromJson(Map<String, dynamic> json) {
    return AnalyticsProductModel(
      productId: int.tryParse('${json['product_id']}'),
      name: json['name'],
      events: _toInt(json['events']),
      visitors: _toInt(json['visitors']),
      views: _toInt(json['views']),
      cartAdds: _toInt(json['cart_adds']),
    );
  }
}

/// Counts of what is waiting for the seller right now.
class SellerActivitiesModel {
  final int newOrderCount;
  final int restockProductCount;
  final int restockRequestCount;

  SellerActivitiesModel({
    this.newOrderCount = 0,
    this.restockProductCount = 0,
    this.restockRequestCount = 0,
  });

  bool get hasAny => newOrderCount > 0 || restockProductCount > 0;

  factory SellerActivitiesModel.fromJson(Map<String, dynamic> json) {
    return SellerActivitiesModel(
      newOrderCount: _toInt(json['new_order_count']),
      restockProductCount: _toInt(json['restock_product_count']),
      restockRequestCount: _toInt(json['restock_request_count']),
    );
  }
}

int _toInt(dynamic value) => int.tryParse('$value') ?? 0;
