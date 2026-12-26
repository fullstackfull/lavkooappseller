import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';

/// Every money figure of a report is a STRING and is kept one.
///
/// The server sends `"4210.00"`, not `4210.0`, so that the figure a reader is
/// shown is the figure the database holds: a double would round it on its way
/// through, and two of them would then be added by somebody. Nothing here parses
/// one, and nothing here adds two.
typedef PlatformMoney = String?;

/// What one market sold in one currency, by the company that sold it.
///
/// A row is one currency AND one selling company, never a currency alone: two
/// companies trading in the same money keep their own books, and a reader of a
/// tax figure needs to know whose they are.
class PlatformSalesRow {
  final String? currency;
  final int? legalEntityId;
  final String? legalEntity;
  final int? orders;
  final PlatformMoney gross;

  const PlatformSalesRow({
    this.currency,
    this.legalEntityId,
    this.legalEntity,
    this.orders,
    this.gross,
  });

  factory PlatformSalesRow.fromJson(Map<String, dynamic> json) =>
      PlatformSalesRow(
        currency: PlatformJson.string(json['currency']),
        legalEntityId: PlatformJson.integer(json['legal_entity_id']),
        legalEntity: PlatformJson.string(json['legal_entity']),
        orders: PlatformJson.integer(json['orders']),
        gross: PlatformJson.string(json['gross']),
      );
}

/// One figure out of several currencies, WITH the rate, the source and the day
/// that justify it.
///
/// It exists only where the owner has written all three down. The app never
/// makes one: if the server sends no figure there is no figure, and the reason
/// beside it says what is missing. An unlabelled total of six currencies would
/// look like money and be none.
class PlatformCombinedSales {
  final String? currency;
  final PlatformMoney gross;
  final String? rateSource;
  final String? rateDate;

  /// The rate each currency was converted at, so a reader can check the figure
  /// rather than trust it.
  final List<PlatformConversionRate> rates;

  const PlatformCombinedSales({
    this.currency,
    this.gross,
    this.rateSource,
    this.rateDate,
    this.rates = const <PlatformConversionRate>[],
  });

  factory PlatformCombinedSales.fromJson(Map<String, dynamic> json) =>
      PlatformCombinedSales(
        currency: PlatformJson.string(json['currency']),
        gross: PlatformJson.string(json['gross']),
        rateSource: PlatformJson.string(json['rate_source']),
        rateDate: PlatformJson.string(json['rate_date']),
        rates: PlatformJson.maps(json['rates'])
            .map(PlatformConversionRate.fromJson)
            .toList(),
      );
}

/// What one currency was converted at. The rate is a string for the reason every
/// other figure here is.
class PlatformConversionRate {
  final String? currency;
  final String? rate;

  const PlatformConversionRate({this.currency, this.rate});

  factory PlatformConversionRate.fromJson(Map<String, dynamic> json) =>
      PlatformConversionRate(
        currency: PlatformJson.string(json['currency']),
        rate: PlatformJson.string(json['rate']),
      );
}

/// What one market SOLD: by currency and company, what could not be priced at
/// all, and a combined figure only where one is justified.
class PlatformSalesSummary {
  /// Null where the installation records no currency on an order, which is not
  /// the same as a market that sold nothing.
  final List<PlatformSalesRow>? byCurrency;

  /// How many of the window's orders record no currency, and why. A figure that
  /// silently left them out would be a smaller truth than one that names them.
  final int? unpricedOrders;
  final String? unpricedReason;
  final PlatformCombinedSales? combined;

  /// Why there is no combined figure, where there is none.
  final String? reason;

  const PlatformSalesSummary({
    this.byCurrency,
    this.unpricedOrders,
    this.unpricedReason,
    this.combined,
    this.reason,
  });

  /// The market was open to be counted and nothing in it was sold.
  bool get isNothing =>
      byCurrency != null && byCurrency!.isEmpty && (unpricedOrders ?? 0) == 0;

  factory PlatformSalesSummary.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> unpriced = PlatformJson.map(json['unpriced']);

    return PlatformSalesSummary(
      byCurrency: json['by_currency'] is List
          ? PlatformJson.maps(json['by_currency'])
              .map(PlatformSalesRow.fromJson)
              .toList()
          : null,
      unpricedOrders: PlatformJson.integer(unpriced['orders']),
      unpricedReason: PlatformJson.string(unpriced['reason']),
      combined: json['combined'] is Map
          ? PlatformCombinedSales.fromJson(PlatformJson.map(json['combined']))
          : null,
      reason: PlatformJson.string(json['reason']),
    );
  }
}
