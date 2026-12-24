import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_configuration_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_overview_models.dart';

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

/// What arrived, by the method it arrived through.
///
/// [paidOrders] and [unpaidOrders] are counted apart and [paid] is the money of
/// the first alone: an order part-paid or still waiting on a gateway carries no
/// amount, because a figure mixing money received with money expected would be
/// neither.
///
/// A [method] of null is its OWN row -- the orders that record none -- and is
/// never folded into the commonest method nor renamed: which methods a market
/// actually takes money through is the question the figure is read for.
class PlatformPaymentRow {
  final String? method;
  final String? currency;
  final int? orders;
  final int? paidOrders;
  final int? unpaidOrders;
  final PlatformMoney paid;

  const PlatformPaymentRow({
    this.method,
    this.currency,
    this.orders,
    this.paidOrders,
    this.unpaidOrders,
    this.paid,
  });

  factory PlatformPaymentRow.fromJson(Map<String, dynamic> json) =>
      PlatformPaymentRow(
        method: PlatformJson.string(json['method']),
        currency: PlatformJson.string(json['currency']),
        orders: PlatformJson.integer(json['orders']),
        paidOrders: PlatformJson.integer(json['paid_orders']),
        unpaidOrders: PlatformJson.integer(json['unpaid_orders']),
        paid: PlatformJson.string(json['paid']),
      );
}

/// The tax one market recorded, in the two shapes tax is recorded in.
///
/// [charged] is tax put ON TOP of the price; [included] is tax that was already
/// INSIDE a tax-included one. **They are never added**: the first is part of what
/// the customer was billed and the second is not, so a sum would double the tax
/// of a market running both.
///
/// [includedNotRecorded] counts the orders sold tax-included whose included
/// amount nothing has written, and [taxIncludedOrders] is how many were sold that
/// way at all, so "4 of 4" and "4 of 200" read differently. Both are null -- not
/// zero -- where the installation cannot tell the two kinds of sale apart.
class PlatformTaxRow {
  final String? currency;
  final int? legalEntityId;
  final String? legalEntity;
  final int? orders;
  final PlatformMoney charged;
  final PlatformMoney included;
  final int? taxIncludedOrders;
  final int? includedNotRecorded;

  const PlatformTaxRow({
    this.currency,
    this.legalEntityId,
    this.legalEntity,
    this.orders,
    this.charged,
    this.included,
    this.taxIncludedOrders,
    this.includedNotRecorded,
  });

  factory PlatformTaxRow.fromJson(Map<String, dynamic> json) => PlatformTaxRow(
        currency: PlatformJson.string(json['currency']),
        legalEntityId: PlatformJson.integer(json['legal_entity_id']),
        legalEntity: PlatformJson.string(json['legal_entity']),
        orders: PlatformJson.integer(json['orders']),
        charged: PlatformJson.string(json['charged']),
        included: PlatformJson.string(json['included']),
        taxIncludedOrders: PlatformJson.integer(json['tax_included_orders']),
        includedNotRecorded:
            PlatformJson.integer(json['included_not_recorded']),
      );
}

/// What then left for the shops, by the company that settled it and in that
/// company's own money. Only what was approved or paid: a draft is a calculation
/// and not a settlement.
class PlatformSettlementRow {
  final int? legalEntityId;
  final String? legalEntity;
  final String? currency;
  final int? settlements;
  final PlatformMoney net;

  const PlatformSettlementRow({
    this.legalEntityId,
    this.legalEntity,
    this.currency,
    this.settlements,
    this.net,
  });

  factory PlatformSettlementRow.fromJson(Map<String, dynamic> json) =>
      PlatformSettlementRow(
        legalEntityId: PlatformJson.integer(json['legal_entity_id']),
        legalEntity: PlatformJson.string(json['legal_entity']),
        currency: PlatformJson.string(json['currency']),
        settlements: PlatformJson.integer(json['settlements']),
        net: PlatformJson.string(json['net']),
      );
}

/// Rows of one kind, or the reason this installation keeps none of them.
///
/// Three blocks of the answer have exactly this shape -- what was taken, the tax,
/// what was settled -- and each sends null rather than an empty list where the
/// columns or the ledger are not there. The distinction is the whole point: a
/// market that settled nothing has no rows, and an installation with no
/// settlement ledger cannot say whether it settled anything at all.
class PlatformReportRows<T> {
  final List<T>? rows;
  final String? reason;

  const PlatformReportRows({this.rows, this.reason});

  /// Whether this installation keeps the record at all. False is not "nothing
  /// happened": it is "this question cannot be asked here".
  bool get recorded => rows != null;

  static PlatformReportRows<T> read<T>(
    Map<String, dynamic> json,
    String member,
    T Function(Map<String, dynamic>) row,
  ) =>
      PlatformReportRows<T>(
        rows: json[member] is List
            ? PlatformJson.maps(json[member]).map(row).toList()
            : null,
        reason: PlatformJson.string(json['reason']),
      );
}

/// ONE market's summary over a window: its orders, its returns, what it sold,
/// what it TOOK, the TAX it recorded and what was settled with its shops.
///
/// **Four money figures, and they are four and not one.** What was billed, what
/// arrived, what the authority is owed out of it and what then left for the shops
/// answer different questions and are never reconciled here: an order billed
/// inside the window and paid after it makes the first two differ legitimately,
/// and a reader who needs them to agree needs the dates, not a sum.
///
/// The tax here is a SUMMARY and not a tax return.
class PlatformReportState {
  final String market;
  final DateTime? generatedAt;
  final PlatformWindowModel? window;

  /// The selling company, where one is recorded, and why not where none is.
  final PlatformLegalEntity? legalEntity;
  final String? legalEntityReason;

  /// How many orders, and how many of each state -- the overview's own figures,
  /// read by the class that already reads them. The report's server sorts the
  /// states by name and the overview's puts the ones it knows first; both are
  /// the server's own order and both are kept, because a state this version has
  /// never heard of must still be shown under the word the server used.
  final PlatformOrderFigures orders;
  final int? refundRequests;
  final int? pendingReturns;
  final PlatformSalesSummary sales;
  final PlatformReportRows<PlatformPaymentRow> payments;

  /// Whether an order that comes from a marketplace records its market on this
  /// installation, and so is in [payments] at all. Null from a server that does
  /// not say.
  final bool? marketplaceOrdersCounted;
  final PlatformReportRows<PlatformTaxRow> tax;

  /// Whether the installation records tax that was already inside a price at
  /// all. Null where the tax block itself is not kept.
  final bool? includedTaxRecorded;
  final PlatformReportRows<PlatformSettlementRow> settlements;

  const PlatformReportState({
    required this.market,
    required this.orders,
    required this.sales,
    required this.payments,
    required this.tax,
    required this.settlements,
    this.generatedAt,
    this.window,
    this.legalEntity,
    this.legalEntityReason,
    this.refundRequests,
    this.pendingReturns,
    this.marketplaceOrdersCounted,
    this.includedTaxRecorded,
  });

  factory PlatformReportState.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> company = PlatformJson.map(json['legal_entity']);
    final Map<String, dynamic> returns = PlatformJson.map(json['returns']);
    final Map<String, dynamic> payments = PlatformJson.map(json['payments']);
    final Map<String, dynamic> tax = PlatformJson.map(json['tax']);
    final String? companyReason = PlatformJson.string(company['reason']);

    return PlatformReportState(
      market: PlatformJson.string(json['market']) ?? '',
      generatedAt: PlatformJson.moment(json['generated_at']),
      window: json['window'] is Map
          ? PlatformWindowModel.fromJson(PlatformJson.map(json['window']))
          : null,
      // A company with a reason beside it is no company: the server sends the
      // reason INSTEAD of the figures, and a row naming nobody would read as one.
      legalEntity: companyReason == null && json['legal_entity'] is Map
          ? PlatformLegalEntity.fromJson(company)
          : null,
      legalEntityReason: companyReason,
      orders: PlatformOrderFigures.fromJson(PlatformJson.map(json['orders'])),
      refundRequests: PlatformJson.integer(returns['refund_requests']),
      pendingReturns: PlatformJson.integer(returns['pending']),
      sales: PlatformSalesSummary.fromJson(PlatformJson.map(json['sales'])),
      payments: PlatformReportRows.read(
          payments, 'by_method', PlatformPaymentRow.fromJson),
      marketplaceOrdersCounted: payments['marketplace_orders_counted'] is bool
          ? payments['marketplace_orders_counted'] as bool
          : null,
      tax: PlatformReportRows.read(tax, 'by_currency', PlatformTaxRow.fromJson),
      includedTaxRecorded: tax['included_recorded'] is bool
          ? tax['included_recorded'] as bool
          : null,
      settlements: PlatformReportRows.read(
          PlatformJson.map(json['settlements']),
          'by_currency',
          PlatformSettlementRow.fromJson),
    );
  }
}
