import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figures_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_main_figure_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_night_panel_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_days_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/screens/order_details_screen.dart';
import 'package:syriacosmeticsmanger/features/reports/widgets/report_widgets.dart';
import 'package:syriacosmeticsmanger/features/statement/controllers/statement_controller.dart';
import 'package:syriacosmeticsmanger/features/statement/domain/models/statement_models.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The account, line by line.
///
/// A seller has been shown four totals and never the entries behind them, so a
/// balance was something to believe or not. Here every line says what it was,
/// what the balance became, which order earned it, and which payout took it out.
///
/// The filter narrows the list. It deliberately does not touch the balances at
/// the top: what a seller can withdraw today does not change because they are
/// looking at last week.
class StatementScreen extends StatefulWidget {
  const StatementScreen({super.key});

  @override
  State<StatementScreen> createState() => _StatementScreenState();
}

class _StatementScreenState extends State<StatementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Provider.of<StatementController>(context, listen: false)
          .getStatement(clearEntryType: true, clearStatus: true, clearDates: true);
    });
  }

  Future<void> _export(StatementController statements) async {
    final String? path = await statements.exportStatement();
    if (!mounted) return;

    showCustomSnackBarWidget(
      path != null
          ? '${getTranslated('saved_to', context) ?? ''} $path'
          : getTranslated('download_failed', context),
      context,
      sanckBarType: path != null ? SnackBarType.success : SnackBarType.error,
    );
  }

  Future<void> _pickRange(StatementController statements) async {
    final DateTimeRange? range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: statements.from != null && statements.to != null
          ? DateTimeRange(start: statements.from!, end: statements.to!)
          : null,
    );

    if (range == null) return;
    await statements.getStatement(from: range.start, to: range.end);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(
        title: getTranslated('statement', context),
        isAction: true,
        isTooltip: true,
        widget: Consumer<StatementController>(
          builder: (context, statements, _) => IconButton(
            onPressed: statements.isExporting ? null : () => _export(statements),
            tooltip: getTranslated('download_csv', context),
            icon: statements.isExporting
                ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.download_outlined),
          ),
        ),
      ),
      body: Consumer<StatementController>(
        builder: (context, statements, _) {
          final StatementSummaryModel summary = statements.summary;
          final List<StatementEntryModel> entries = statements.entries;

          if (statements.statement == null) {
            return LavkooUnreadWidget(
              why: statements.whyNotRead(),
              again: statements.getStatement,
              waiting: const LavkooBonesWidget(height: 180, count: 3, padding: EdgeInsets.fromLTRB(16, 6, 16, 0)),
            );
          }

          return RefreshIndicator(
            onRefresh: () => statements.getStatement(),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                  sliver: SliverList.list(children: [
                    // The account, never the filter. Narrowing to last week must not
                    // change what can be withdrawn today.
                    //
                    // Two currencies and there is no one balance to show, so the
                    // reason is shown where the figure would have been and each
                    // currency is listed under it. The screen must never print the
                    // refusal as 0.00: a zero is a figure a seller acts on.
                    if (summary.totalsRefused)
                      ..._perCurrency(context, summary)
                    else
                      ..._account(context, summary),
                    LavkooSectionTitleWidget(
                      title: getTranslated('account_entries', context)!,
                      note: getTranslated('the_choice_leaves_the_balance', context),
                      padding: const EdgeInsetsDirectional.fromSTEB(4, 20, 4, 12),
                    ),
                  ]),
                ),
                SliverToBoxAdapter(child: _filters(context, statements)),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverToBoxAdapter(child: _range(context, summary)),
                ),
                if (entries.isEmpty)
                  SliverToBoxAdapter(
                    child: statements.isLoading
                        ? const LavkooBonesWidget(count: 4, padding: EdgeInsets.symmetric(horizontal: 16))
                        : LavkooEmptyWidget(
                            scene: LavkooScene.receipt,
                            title: getTranslated('no_entries_yet', context)!,
                            note: getTranslated('no_entries_yet_note', context),
                            action: statements.from == null && statements.to == null && statements.entryType == null
                                ? null
                                : OutlinedButton(
                                    onPressed: () => statements.getStatement(clearDates: true, clearEntryType: true),
                                    child: Text(getTranslated('clear', context)!),
                                  ),
                          ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                    sliver: SliverList.builder(
                      itemCount: entries.length,
                      itemBuilder: (BuildContext context, int index) =>
                          AmountsInWidget(
                            currencyCode: entries[index].currencyCode,
                            child: Builder(builder: (BuildContext context) => _entry(context, entries[index], index == 0 ? null : entries[index - 1])),
                          ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _account(BuildContext context, StatementSummaryModel summary) {
    String money(double? amount) => PriceConverter.convertPrice(context, amount ?? 0);
    LavkooFigure figure(String name, double? amount, IconData icon) =>
        LavkooFigure(name: getTranslated(name, context) ?? name, value: money(amount), icon: icon);

    return [
      LavkooNightPanelWidget(
        margin: EdgeInsets.zero,
        child: Column(children: [
          LavkooMainFigureWidget(
            name: getTranslated('withdrawable_balance', context)!,
            value: money(summary.withdrawable),
          ),
          const Divider(height: 24),
          LavkooFactWidget(name: getTranslated('balance', context)!, value: money(summary.balance)),
        ]),
      ),
      const SizedBox(height: 12),
      LavkooFiguresWidget(margin: EdgeInsets.zero, figures: [
        figure('available', summary.available, Icons.check_circle_outline_rounded),
        figure('pending', summary.pending, Icons.hourglass_top_rounded),
        figure('reserved', summary.reserved, Icons.lock_outline_rounded),
        figure('paid', summary.paid, Icons.north_east_rounded),
      ]),
    ];
  }

  /// The range, which does follow the filter — and says so by sitting under the
  /// filter rather than beside the balances.
  Widget _range(BuildContext context, StatementSummaryModel summary) {
    final LavkooPalette palette = LavkooPalette.of(context);
    String money(double? amount) => PriceConverter.convertPrice(context, amount ?? 0);

    return LavkooFiguresWidget(figures: [
      LavkooFigure(name: getTranslated('entries', context)!, value: '${summary.rangeEntries}'),
      if (summary.totalsRefused)
        for (final group in summary.rangeByCurrency)
          LavkooFigure(name: group.currencyCode, value: _amount(context, group.currencyCode, group['net']))
      else ...[
        LavkooFigure(name: getTranslated('net', context)!, value: money(summary.rangeNet)),
        LavkooFigure(
            name: getTranslated('credited', context)!, value: money(summary.rangeCredits), color: palette.success),
        LavkooFigure(
            name: getTranslated('debited', context)!, value: money(summary.rangeDebits), color: palette.error),
      ],
    ]);
  }

  /// The balances of a seller whose ledger holds more than one currency.
  ///
  /// The reason first, in the seller's language, then one card per currency with
  /// that currency's own real figures. Deliberately not a single number with a
  /// footnote: the figure is the thing a seller reads, and there isn't one.
  List<Widget> _perCurrency(BuildContext context, StatementSummaryModel summary) {
    return [
      ReportRefusalWidget(
          reason: getTranslated(summary.totalsRefusedBecause!, context) ?? summary.totalsRefusedBecause!),
      ...summary.bucketsByCurrency.map((group) => LavkooGroupWidget(
            title: group.currencyCode,
            child: Column(children: [
              ReportRowWidget(label: 'available', value: _amount(context, group.currencyCode, group['available'])),
              ReportRowWidget(label: 'pending', value: _amount(context, group.currencyCode, group['pending'])),
              ReportRowWidget(label: 'reserved', value: _amount(context, group.currencyCode, group['reserved'])),
              ReportRowWidget(label: 'paid', value: _amount(context, group.currencyCode, group['paid'])),
              const Divider(height: 20),
              LavkooFactWidget(
                  name: getTranslated('balance', context)!, value: _amount(context, group.currencyCode, group['balance']), isStrong: true),
            ]),
          )),
    ];
  }

  /// A figure in its own currency, never converted to the display currency: the
  /// point of the per-currency answer is that these are different kinds of money.
  String _amount(BuildContext context, String currencyCode, double? figure) =>
      figure == null
          ? '—'
          : PriceConverter.amountOfCurrency(context, figure, currencyCode);

  Widget _filters(BuildContext context, StatementController statements) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      LavkooChoicesWidget<String?>(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        choices: <String?, String>{
          null: getTranslated('all', context) ?? '',
          for (final String type in statements.statement?.entryTypes ?? const <String>[])
            type: getTranslated('ledger_$type', context) ?? type,
        },
        chosen: statements.entryType,
        onChosen: (String? type) => type == null
            ? statements.getStatement(clearEntryType: true)
            : statements.getStatement(entryType: type),
      ),
      LavkooDaysWidget(
        from: statements.from,
        to: statements.to,
        onPick: () => _pickRange(statements),
        onClear: () => statements.getStatement(clearDates: true),
      ),
    ]);
  }

  /// One line of the account: what it was and by how much, where it came from, and what the balance
  /// became with it. The day stands over the first line of it.
  Widget _entry(BuildContext context, StatementEntryModel entry, StatementEntryModel? before) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet = robotoRegular.copyWith(fontSize: 12.5, height: 1.5, color: palette.mutedText);
    final DateTime? day = DayNames.dateOnly(entry.createdAt);
    final bool startsADay = day != null && day != DayNames.dateOnly(before?.createdAt);
    final String origin = [
      if (entry.orderId != null) '${getTranslated('order', context) ?? ''} #${entry.orderId}',
      if (entry.payoutReference != null) entry.payoutReference!,
      if (entry.settlementReference != null) entry.settlementReference!,
      if (entry.description != null && entry.description!.isNotEmpty) entry.description!,
    ].join(' · ');

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (startsADay)
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(4, before == null ? 4 : 14, 4, 8),
          child: Semantics(
            header: true,
            child: Text(DayNames.near(context, day),
                style: robotoMedium.copyWith(fontSize: 13.5, color: palette.mutedText)),
          ),
        ),
      LavkooCardWidget(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        corner: 20,
        // Every line opens the thing that produced it, which is what makes the
        // balance checkable rather than merely visible.
        onTap: entry.orderId == null
            ? null
            : () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => OrderDetailsScreen(orderId: entry.orderId),
                )),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Icon(entry.isCredit ? Icons.south_west_rounded : Icons.north_east_rounded,
                size: 19, color: entry.isCredit ? palette.success : palette.error),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(getTranslated('ledger_${entry.entryType}', context) ?? entry.entryType,
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: robotoBold.copyWith(fontSize: 14.5, color: palette.text)),
              if (origin.isNotEmpty)
                Text(origin, maxLines: 2, overflow: TextOverflow.ellipsis, style: quiet),
              if (entry.createdAt != null) Text(DayNames.hour(context, entry.createdAt), style: quiet),
              // Money still inside the return window, and when it comes out.
              if (entry.isPending && entry.availableAt != null)
                Text('${getTranslated('available_on', context) ?? ''} ${DayNames.day(context, entry.availableAt)}',
                    style: quiet.copyWith(color: palette.warning)),
            ]),
          ),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(
              entry.isCredit
                  ? PriceConverter.convertPrice(context, entry.credit)
                  : '\u2066- ${PriceConverter.convertPrice(context, entry.debit)}\u2069',
              style: robotoBold.copyWith(
                  fontSize: 16, color: entry.isCredit ? palette.success : palette.error),
            ),
            // What the balance became — read from the ledger, not added up here.
            Text('${getTranslated('balance', context)} ${PriceConverter.convertPrice(context, entry.balanceAfter)}',
                style: quiet),
          ]),
        ]),
      ),
    ]);
  }
}
