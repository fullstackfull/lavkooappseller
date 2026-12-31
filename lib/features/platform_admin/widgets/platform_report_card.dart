import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_state_mark.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_wayside_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_configuration_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_overview_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_report_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_doorway.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_card.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// ONE market's summary over a window: whose books it is in, its orders and what came back, and the road its money takes -- what
/// was billed, what arrived, the tax in it, and what then left for the shops.
///
/// **The four stations of that road are never added.** They answer different questions, and a reader who needs them to agree
/// needs the dates, not a sum. Nothing here adds two of them, and nothing here adds two currencies: a combined figure is shown
/// only where the SERVER sent one, with the rate, the source and the day that justify it.
///
/// **A block that sends null sends a reason instead of figures**, and the reason is shown in place of them. Null is not zero
/// here: it means the column, the ledger or the record is not on this installation, so the question cannot be asked -- while
/// zero would say a market sold, took or settled nothing.
class PlatformReportCard extends StatelessWidget {
  final PlatformReportState report;

  const PlatformReportCard({super.key, required this.report});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _Letterhead(report: report),
          const SizedBox(height: 14),
          _OrdersAndReturns(report: report),
          const SizedBox(height: 26),
          _Station(
            icon: Icons.receipt_long_outlined,
            title: getTranslated('platform_admin_sold', context)!,
            children: _sold(context, report.sales),
          ),
          _Station(
            icon: Icons.payments_outlined,
            title: getTranslated('platform_admin_took', context)!,
            children: _took(context),
          ),
          _Station(
            icon: Icons.percent_rounded,
            title: getTranslated('platform_admin_tax_recorded', context)!,
            children: _tax(context),
          ),
          _Station(
            icon: Icons.storefront_outlined,
            title: getTranslated('platform_admin_settled', context)!,
            isLast: true,
            children: _settled(context),
          ),
          const SizedBox(height: 14),
          PlatformFigureNote(
              text: getTranslated('platform_admin_four_figures', context)!),
        ],
      );

  /// What the market billed, by currency and company.
  List<Widget> _sold(BuildContext context, PlatformSalesSummary sales) {
    final List<PlatformSalesRow>? rows = sales.byCurrency;
    if (rows == null) return <Widget>[_why(context, sales.reason)];

    final int? unpriced = sales.unpricedOrders;

    return <Widget>[
      for (final PlatformSalesRow row in rows)
        _Money(
          currency: row.currency,
          of: row.legalEntity,
          name: getTranslated('platform_admin_billed', context)!,
          amount: row.gross,
          facts: <(String, String)>[
            if (row.orders != null)
              (getTranslated('orders', context)!, '${row.orders}'),
          ],
        ),
      // Counted and named rather than left out: orders that record no
      // currency are part of the window and no part of any figure above.
      if (unpriced != null && unpriced > 0) ...<Widget>[
        PlatformFigureRow(
            label: getTranslated('platform_admin_orders_unpriced', context)!,
            value: '$unpriced'),
        if (sales.unpricedReason != null) _why(context, sales.unpricedReason),
      ],
      if (sales.combined != null)
        _Combined(combined: sales.combined!)
      else if (sales.reason != null)
        PlatformFigureNote(
            text: PlatformAdminTexts.combinedReason(context, sales.reason)!),
    ];
  }

  /// What arrived, by the method it arrived through.
  List<Widget> _took(BuildContext context) {
    final List<PlatformPaymentRow>? rows = report.payments.rows;
    if (rows == null) return <Widget>[_why(context, report.payments.reason)];

    return <Widget>[
      for (final PlatformPaymentRow row in rows)
        // No amount at all on a row whose money the market does not
        // record: the orders are counted and nothing is claimed of them.
        _Money(
          currency: row.currency,
          of: PlatformAdminTexts.paymentMethod(context, row.method),
          name: getTranslated('platform_admin_money_received', context)!,
          amount: row.paid,
          facts: <(String, String)>[
            if (row.orders != null)
              (getTranslated('orders', context)!, '${row.orders}'),
            if (row.paidOrders != null)
              (
                getTranslated('platform_admin_paid_orders', context)!,
                '${row.paidOrders}'
              ),
            if (row.unpaidOrders != null)
              (
                getTranslated('platform_admin_unpaid_orders', context)!,
                '${row.unpaidOrders}'
              ),
          ],
        ),
      if (report.marketplaceOrdersCounted == false)
        PlatformFigureNote(
            text: getTranslated(
                'platform_admin_marketplace_orders_not_counted', context)!),
    ];
  }

  /// The tax the market recorded, in both shapes, never added together.
  List<Widget> _tax(BuildContext context) {
    final List<PlatformTaxRow>? rows = report.tax.rows;
    if (rows == null) return <Widget>[_why(context, report.tax.reason)];

    return <Widget>[
      for (final PlatformTaxRow row in rows)
        _Money(
          currency: row.currency,
          of: row.legalEntity,
          name: getTranslated('platform_admin_tax_on_top', context)!,
          amount: row.charged,
          facts: <(String, String)>[
            if (row.included != null)
              (
                getTranslated('platform_admin_tax_inside', context)!,
                PlatformAdminTexts.money(row.included!, row.currency, language: AmountInWords.languageOf(context))
              ),
            if (row.orders != null)
              (getTranslated('orders', context)!, '${row.orders}'),
            if (row.taxIncludedOrders != null)
              (
                getTranslated('platform_admin_sold_tax_included', context)!,
                '${row.taxIncludedOrders}'
              ),
            // Counted from the tax MODEL and not from the amount being
            // absent: an ordinary tax-on-top sale has no included tax to
            // record and is not a gap.
            if (row.includedNotRecorded != null)
              (
                getTranslated('platform_admin_included_not_written', context)!,
                '${row.includedNotRecorded}'
              ),
          ],
        ),
      if (report.includedTaxRecorded == false)
        PlatformFigureNote(
            text: getTranslated(
                'platform_admin_included_never_written', context)!),
      PlatformFigureNote(
          text: getTranslated('platform_admin_tax_is_a_summary', context)!),
    ];
  }

  /// What then left for the shops.
  List<Widget> _settled(BuildContext context) {
    final List<PlatformSettlementRow>? rows = report.settlements.rows;
    if (rows == null) {
      return <Widget>[_why(context, report.settlements.reason)];
    }

    return <Widget>[
      for (final PlatformSettlementRow row in rows)
        _Money(
          currency: row.currency,
          of: row.legalEntity,
          name: getTranslated('platform_admin_net_settled', context)!,
          amount: row.net,
          facts: <(String, String)>[
            if (row.settlements != null)
              (
                getTranslated('platform_admin_settlements_count', context)!,
                '${row.settlements}'
              ),
          ],
        ),
    ];
  }

  static Widget _why(BuildContext context, String? reason) =>
      PlatformFigureNote(
          text: PlatformAdminTexts.reportReason(context, reason)!);
}

/// The head of the letter: the door of the market, and the company its money belongs to.
class _Letterhead extends StatelessWidget {
  const _Letterhead({required this.report});

  final PlatformReportState report;

  @override
  Widget build(BuildContext context) {
    final PlatformLegalEntity? company = report.legalEntity;
    final String? reason = report.legalEntityReason;

    return LavkooPaperWidget(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Row(children: <Widget>[
        PlatformDoorway.of(report.market, isLit: true),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (company?.name != null)
                  _name(context, 'platform_admin_selling_company',
                      company!.name!, 17),
                if (company?.tradeName != null)
                  _name(context, 'platform_admin_trading_as',
                      company!.tradeName!, 15),
                if (reason != null)
                  PlatformFigureNote(
                      text: PlatformAdminTexts.reportReason(context, reason)!),
              ]),
        ),
      ]),
    );
  }

  static Widget _name(
      BuildContext context, String what, String name, double size) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(getTranslated(what, context)!,
                style: LavkooType.small.copyWith(
                    fontWeight: FontWeight.w500, color: palette.mutedText)),
            LavkooNameText(name,
                style: LavkooType.words(size, FontWeight.w800, palette.text)
                    .copyWith(height: 1.35)),
          ]),
    );
  }
}

/// How many orders, how far they are, and how many came back.
class _OrdersAndReturns extends StatelessWidget {
  const _OrdersAndReturns({required this.report});

  final PlatformReportState report;

  @override
  Widget build(BuildContext context) => LavkooStageWidget(
        margin: EdgeInsets.zero,
        child: Builder(builder: _onTheStage),
      );

  Widget _onTheStage(BuildContext context) {
    final PlatformOrderFigures orders = report.orders;
    final List<MapEntry<String, int>> states = orders.byStatus.entries
        .where((MapEntry<String, int> entry) => entry.value > 0)
        .toList();
    final int most = states.fold(
        1, (int so, MapEntry<String, int> one) => math.max(so, one.value));

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LavkooStageNameWidget(
              getTranslated('platform_admin_orders_and_returns', context)!),
          const SizedBox(height: 6),
          LavkooFigureText(orders.total.grouped, size: 50, weight: 200),
          Text(getTranslated('platform_admin_orders_in_window', context)!,
              style: LavkooType.note.copyWith(
                  height: 1.5, color: LavkooPalette.of(context).secondText)),
          if (states.isNotEmpty) const SizedBox(height: 14),
          for (final MapEntry<String, int> state in states)
            _State(status: state.key, count: state.value, most: most),
          if (report.refundRequests != null || report.pendingReturns != null)
            const SizedBox(height: 10),
          if (report.refundRequests != null)
            PlatformFigureRow(
                label: getTranslated('platform_admin_refund_requests', context)!,
                value: '${report.refundRequests}'),
          if (report.pendingReturns != null)
            PlatformFigureRow(
                label:
                    getTranslated('platform_admin_returns_still_open', context)!,
                value: '${report.pendingReturns}'),
        ]);
  }
}

/// How many orders are in one state, beside the most there are in any.
class _State extends StatelessWidget {
  const _State({required this.status, required this.count, required this.most});

  final String status;
  final int count;
  final int most;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: <Widget>[
        LavkooStateMark(LavkooState.ofOrder(status)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('${PlatformAdminTexts.orderStatus(context, status)} $count',
                    style: LavkooType.words(14, FontWeight.w600, palette.text)
                        .copyWith(height: 1.4)),
                const SizedBox(height: 4),
                FractionallySizedBox(
                  widthFactor: math.max(.02, count / most),
                  child: Container(
                    height: 5,
                    decoration: BoxDecoration(
                      color: LavkooPillWidget.colorOfOrder(context, status),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ]),
        ),
      ]),
    );
  }
}

/// One station of the road the money takes.
class _Station extends StatelessWidget {
  const _Station(
      {required this.icon,
      required this.title,
      required this.children,
      this.isLast = false});

  final IconData icon;
  final String title;
  final List<Widget> children;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooWaysideWidget(
      markSize: 40,
      on: isLast ? LavkooRoadOn.ends : LavkooRoadOn.travelled,
      mark: PlatformAdminEmblem(icon: icon, size: 40, color: palette.accent),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: <Widget>[
            Text(title,
                style: LavkooType.title
                    .copyWith(height: 1.5, color: palette.text)),
            ...children,
          ]),
    );
  }
}

/// The amount of ONE currency and one company or method, under a caption naming both.
///
/// The caption is what keeps the figures from being added: a slip headed "SAR -- Lavkoo Arabia" cannot be read as the market's
/// total, and in every station a market may have several.
class _Money extends StatelessWidget {
  const _Money(
      {required this.currency,
      required this.of,
      required this.name,
      required this.amount,
      required this.facts});

  final String? currency;
  final String? of;
  final String name;
  final String? amount;
  final List<(String, String)> facts;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String caption = <String?>[currency, of].nonNulls.join(' \u2014 ');

    return LavkooPaperWidget(
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 12),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (caption.isNotEmpty)
              LavkooNameText(caption,
                  style: LavkooType.small
                      .copyWith(height: 1.5, color: palette.accent)),
            if (amount != null) ...<Widget>[
              const SizedBox(height: 2),
              LavkooFigureText(PlatformAdminTexts.money(amount!, currency, language: AmountInWords.languageOf(context)),
                  size: 27, weight: 300),
              Text(name,
                  style: LavkooType.note
                      .copyWith(height: 1.5, color: palette.secondText)),
              if (facts.isNotEmpty) const SizedBox(height: 6),
            ],
            for (final (String label, String value) in facts)
              PlatformFigureRow(label: label, value: value),
          ]),
    );
  }
}

/// The one figure across currencies, shown only WITH what justifies it.
class _Combined extends StatelessWidget {
  const _Combined({required this.combined});

  final PlatformCombinedSales combined;

  @override
  Widget build(BuildContext context) {
    final String word = getTranslated('platform_admin_combined', context)!;

    return _Money(
      currency: combined.currency,
      of: null,
      name: combined.currency == null ? word : '$word (${combined.currency})',
      amount: combined.gross,
      facts: <(String, String)>[
        if (combined.rateSource != null)
          (
            getTranslated('platform_admin_rate_source', context)!,
            combined.rateSource!
          ),
        if (combined.rateDate != null)
          (
            getTranslated('platform_admin_rate_date', context)!,
            combined.rateDate!
          ),
        for (final PlatformConversionRate rate in combined.rates)
          if (rate.currency != null && rate.rate != null)
            (rate.currency!, rate.rate!),
      ],
    );
  }
}
