import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_configuration_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_overview_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_report_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_card.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// ONE market's summary over a window: its orders, its returns, what it sold,
/// what it TOOK, the TAX it recorded and what was settled with its shops.
///
/// **The four money figures are drawn as four panels and never as one.** What
/// was billed, what arrived, what the authority is owed out of it and what then
/// left for the shops answer different questions; a reader who needs them to
/// agree needs the dates, not a sum. Nothing here adds two of them, and nothing
/// here adds two currencies: a combined figure is shown only where the SERVER
/// sent one, with the rate, the source and the day that justify it.
///
/// **A block that sends null sends a reason instead of figures**, and the reason
/// is shown in place of them. Null is not zero here: it means the column, the
/// ledger or the record is not on this installation, so the question cannot be
/// asked -- while zero would say a market sold, took or settled nothing.
class PlatformReportCard extends StatelessWidget {
  final PlatformReportState report;

  const PlatformReportCard({super.key, required this.report});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          PlatformAdminPanel(child: _Company(report: report)),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          PlatformAdminPanel(child: _OrdersAndReturns(report: report)),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          PlatformAdminPanel(child: _Sold(sales: report.sales)),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          PlatformAdminPanel(
              child: _Took(
                  payments: report.payments,
                  marketplaceOrdersCounted: report.marketplaceOrdersCounted)),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          PlatformAdminPanel(
              child: _Tax(
                  tax: report.tax,
                  includedRecorded: report.includedTaxRecorded)),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          PlatformAdminPanel(child: _Settled(settlements: report.settlements)),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          PlatformFigureNote(
              text: getTranslated('platform_admin_four_figures', context)!),
        ],
      );
}

/// Whose books the money of this market belongs in.
///
/// Labelled rows and NO heading of their own, exactly as the configuration card
/// draws the same company: a heading reading "Selling company" over a row
/// labelled "Selling company" would be the same words twice.
class _Company extends StatelessWidget {
  final PlatformReportState report;

  const _Company({required this.report});

  @override
  Widget build(BuildContext context) {
    final PlatformLegalEntity? company = report.legalEntity;
    final String? reason = report.legalEntityReason;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (company?.name != null)
          PlatformFigureRow(
              label: getTranslated('platform_admin_selling_company', context)!,
              value: company!.name!),
        if (company?.tradeName != null)
          PlatformFigureRow(
              label: getTranslated('platform_admin_trading_as', context)!,
              value: company!.tradeName!),
        if (reason != null)
          PlatformFigureNote(
              text: PlatformAdminTexts.reportReason(context, reason)!),
      ],
    );
  }
}

/// How many orders, in which state, and how many came back.
class _OrdersAndReturns extends StatelessWidget {
  final PlatformReportState report;

  const _OrdersAndReturns({required this.report});

  @override
  Widget build(BuildContext context) {
    final PlatformOrderFigures orders = report.orders;
    final List<MapEntry<String, int>> statuses = orders.byStatus.entries
        .where((MapEntry<String, int> entry) => entry.value > 0)
        .toList();
    final int? refunds = report.refundRequests;
    final int? pending = report.pendingReturns;

    return PlatformAdminPanelHeading(
      title: getTranslated('platform_admin_orders_and_returns', context)!,
      children: <Widget>[
        PlatformFigureRow(
            label: getTranslated('platform_admin_orders_in_window', context)!,
            value: '${orders.total}',
            emphasised: true),
        if (statuses.isNotEmpty) ...<Widget>[
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          Wrap(
            spacing: Dimensions.paddingSizeExtraSmall,
            runSpacing: Dimensions.paddingSizeExtraSmall,
            children: statuses
                .map((MapEntry<String, int> entry) => PlatformAdminTag(
                      label:
                          '${PlatformAdminTexts.orderStatus(context, entry.key)} ${entry.value}',
                      color: Theme.of(context).primaryColor,
                    ))
                .toList(),
          ),
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        ],
        if (refunds != null)
          PlatformFigureRow(
              label: getTranslated('platform_admin_refund_requests', context)!,
              value: '$refunds'),
        if (pending != null)
          PlatformFigureRow(
              label:
                  getTranslated('platform_admin_returns_still_open', context)!,
              value: '$pending'),
      ],
    );
  }
}

/// What the market billed, by currency and company.
class _Sold extends StatelessWidget {
  final PlatformSalesSummary sales;

  const _Sold({required this.sales});

  @override
  Widget build(BuildContext context) {
    final List<PlatformSalesRow>? rows = sales.byCurrency;
    final int? unpriced = sales.unpricedOrders;
    final String? unpricedReason = sales.unpricedReason;
    final PlatformCombinedSales? combined = sales.combined;
    final String? reason = sales.reason;

    return PlatformAdminPanelHeading(
      title: getTranslated('platform_admin_sold', context)!,
      children: <Widget>[
        if (rows == null)
          PlatformFigureNote(
              text: PlatformAdminTexts.reportReason(context, reason)!)
        else ...<Widget>[
          for (final PlatformSalesRow row in rows)
            _Grouped(
              currency: row.currency,
              company: row.legalEntity,
              rows: <Widget>[
                if (row.orders != null)
                  PlatformFigureRow(
                      label: getTranslated('orders', context)!,
                      value: '${row.orders}'),
                if (row.gross != null)
                  PlatformFigureRow(
                      label: getTranslated('platform_admin_billed', context)!,
                      value: row.gross!,
                      emphasised: true),
              ],
            ),
          // Counted and named rather than left out: orders that record no
          // currency are part of the window and no part of any figure above.
          if (unpriced != null && unpriced > 0) ...<Widget>[
            PlatformFigureRow(
                label:
                    getTranslated('platform_admin_orders_unpriced', context)!,
                value: '$unpriced'),
            if (unpricedReason != null)
              PlatformFigureNote(
                  text: PlatformAdminTexts.reportReason(
                      context, unpricedReason)!),
          ],
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          if (combined != null)
            _Combined(combined: combined)
          else if (reason != null)
            PlatformFigureNote(
                text: PlatformAdminTexts.combinedReason(context, reason)!),
        ],
      ],
    );
  }
}

/// The one figure across currencies, shown only WITH what justifies it.
class _Combined extends StatelessWidget {
  final PlatformCombinedSales combined;

  const _Combined({required this.combined});

  @override
  Widget build(BuildContext context) {
    final String? gross = combined.gross;
    final String? source = combined.rateSource;
    final String? date = combined.rateDate;

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (gross != null)
            PlatformFigureRow(
                label: combined.currency == null
                    ? getTranslated('platform_admin_combined', context)!
                    : '${getTranslated('platform_admin_combined', context)!} (${combined.currency})',
                value: gross,
                emphasised: true),
          if (source != null)
            PlatformFigureRow(
                label: getTranslated('platform_admin_rate_source', context)!,
                value: source),
          if (date != null)
            PlatformFigureRow(
                label: getTranslated('platform_admin_rate_date', context)!,
                value: date),
          for (final PlatformConversionRate rate in combined.rates)
            if (rate.currency != null && rate.rate != null)
              PlatformFigureRow(label: rate.currency!, value: rate.rate!),
        ]);
  }
}

/// What arrived, by the method it arrived through.
class _Took extends StatelessWidget {
  final PlatformReportRows<PlatformPaymentRow> payments;
  final bool? marketplaceOrdersCounted;

  const _Took({required this.payments, this.marketplaceOrdersCounted});

  @override
  Widget build(BuildContext context) {
    final List<PlatformPaymentRow>? rows = payments.rows;

    return PlatformAdminPanelHeading(
      title: getTranslated('platform_admin_took', context)!,
      children: <Widget>[
        if (rows == null)
          PlatformFigureNote(
              text: PlatformAdminTexts.reportReason(context, payments.reason)!)
        else
          for (final PlatformPaymentRow row in rows)
            _Grouped(
              currency: row.currency,
              company: PlatformAdminTexts.paymentMethod(context, row.method),
              rows: <Widget>[
                if (row.orders != null)
                  PlatformFigureRow(
                      label: getTranslated('orders', context)!,
                      value: '${row.orders}'),
                if (row.paidOrders != null)
                  PlatformFigureRow(
                      label:
                          getTranslated('platform_admin_paid_orders', context)!,
                      value: '${row.paidOrders}'),
                if (row.unpaidOrders != null)
                  PlatformFigureRow(
                      label: getTranslated(
                          'platform_admin_unpaid_orders', context)!,
                      value: '${row.unpaidOrders}'),
                // No amount at all on a row whose money the market does not
                // record: the orders are counted and nothing is claimed of them.
                if (row.paid != null)
                  PlatformFigureRow(
                      label: getTranslated(
                          'platform_admin_money_received', context)!,
                      value: row.paid!,
                      emphasised: true),
              ],
            ),
        if (rows != null && marketplaceOrdersCounted == false)
          PlatformFigureNote(
              text: getTranslated(
                  'platform_admin_marketplace_orders_not_counted', context)!),
      ],
    );
  }
}

/// The tax the market recorded, in both shapes, never added together.
class _Tax extends StatelessWidget {
  final PlatformReportRows<PlatformTaxRow> tax;
  final bool? includedRecorded;

  const _Tax({required this.tax, required this.includedRecorded});

  @override
  Widget build(BuildContext context) {
    final List<PlatformTaxRow>? rows = tax.rows;

    return PlatformAdminPanelHeading(
      title: getTranslated('platform_admin_tax_recorded', context)!,
      children: <Widget>[
        if (rows == null)
          PlatformFigureNote(
              text: PlatformAdminTexts.reportReason(context, tax.reason)!)
        else ...<Widget>[
          for (final PlatformTaxRow row in rows)
            _Grouped(
              currency: row.currency,
              company: row.legalEntity,
              rows: <Widget>[
                if (row.orders != null)
                  PlatformFigureRow(
                      label: getTranslated('orders', context)!,
                      value: '${row.orders}'),
                if (row.charged != null)
                  PlatformFigureRow(
                      label:
                          getTranslated('platform_admin_tax_on_top', context)!,
                      value: row.charged!,
                      emphasised: true),
                if (row.included != null)
                  PlatformFigureRow(
                      label:
                          getTranslated('platform_admin_tax_inside', context)!,
                      value: row.included!),
                if (row.taxIncludedOrders != null)
                  PlatformFigureRow(
                      label: getTranslated(
                          'platform_admin_sold_tax_included', context)!,
                      value: '${row.taxIncludedOrders}'),
                // Counted from the tax MODEL and not from the amount being
                // absent: an ordinary tax-on-top sale has no included tax to
                // record and is not a gap.
                if (row.includedNotRecorded != null)
                  PlatformFigureRow(
                      label: getTranslated(
                          'platform_admin_included_not_written', context)!,
                      value: '${row.includedNotRecorded}'),
              ],
            ),
          if (includedRecorded == false)
            PlatformFigureNote(
                text: getTranslated(
                    'platform_admin_included_never_written', context)!),
          PlatformFigureNote(
              text: getTranslated('platform_admin_tax_is_a_summary', context)!),
        ],
      ],
    );
  }
}

/// What then left for the shops.
class _Settled extends StatelessWidget {
  final PlatformReportRows<PlatformSettlementRow> settlements;

  const _Settled({required this.settlements});

  @override
  Widget build(BuildContext context) {
    final List<PlatformSettlementRow>? rows = settlements.rows;

    return PlatformAdminPanelHeading(
      title: getTranslated('platform_admin_settled', context)!,
      children: <Widget>[
        if (rows == null)
          PlatformFigureNote(
              text:
                  PlatformAdminTexts.reportReason(context, settlements.reason)!)
        else
          for (final PlatformSettlementRow row in rows)
            _Grouped(
              currency: row.currency,
              company: row.legalEntity,
              rows: <Widget>[
                if (row.settlements != null)
                  PlatformFigureRow(
                      label: getTranslated(
                          'platform_admin_settlements_count', context)!,
                      value: '${row.settlements}'),
                if (row.net != null)
                  PlatformFigureRow(
                      label:
                          getTranslated('platform_admin_net_settled', context)!,
                      value: row.net!,
                      emphasised: true),
              ],
            ),
      ],
    );
  }
}

/// The figures of ONE currency and one company, under a caption naming both.
///
/// The caption is what keeps the figures from being added: a row headed "SAR -
/// Lavkoo Arabia" cannot be read as the market's total, and in every block here
/// a market may have several.
class _Grouped extends StatelessWidget {
  final String? currency;
  final String? company;
  final List<Widget> rows;

  const _Grouped(
      {required this.currency, required this.company, required this.rows});

  @override
  Widget build(BuildContext context) {
    final List<String> caption = <String>[
      if (currency != null) currency!,
      if (company != null) company!,
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeExtraSmall),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (caption.isNotEmpty)
              Text(
                caption.join(' \u2014 '),
                style: robotoMedium.copyWith(
                    fontSize: Dimensions.fontSizeSmall,
                    color: Theme.of(context).primaryColor),
              ),
            ...rows,
          ]),
    );
  }
}
