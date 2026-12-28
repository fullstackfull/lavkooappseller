import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_days_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_key_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/pick_lavkoo_days.dart';
import 'package:syriacosmeticsmanger/features/statement/controllers/statement_controller.dart';
import 'package:syriacosmeticsmanger/features/statement/domain/models/statement_models.dart';
import 'package:syriacosmeticsmanger/features/statement/widgets/balance_thread_widget.dart';
import 'package:syriacosmeticsmanger/features/statement/widgets/in_and_out_widget.dart';
import 'package:syriacosmeticsmanger/features/statement/widgets/statement_account_widget.dart';
import 'package:syriacosmeticsmanger/features/statement/widgets/statement_line_widget.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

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
    final DateTimeRange? range = await pickLavkooDays(
      context,
      first: DateTime(2020),
      last: DateTime.now(),
      from: statements.from,
      to: statements.to,
    );

    if (range == null) return;
    await statements.getStatement(from: range.start, to: range.end);
  }

  /// The currency that is looked at, where the account has several.
  String? _currency;

  String? _shownCurrency(StatementSummaryModel summary) =>
      _currency ?? summary.bucketsByCurrency.firstOrNull?.currencyCode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('statement', context)),
      body: Consumer<StatementController>(
        builder: (BuildContext context, StatementController statements, _) {
          if (statements.statement == null) {
            return LavkooUnreadWidget(
              why: statements.whyNotRead(),
              again: statements.getStatement,
              waiting: ListView(padding: const EdgeInsets.only(top: 6), children: const <Widget>[
                LavkooBonesWidget(of: LavkooBones.stage, height: 210),
                SizedBox(height: 20),
                LavkooBonesWidget(of: LavkooBones.row, count: 5),
              ]),
            );
          }

          return RefreshIndicator(
            onRefresh: () => statements.getStatement(),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: <Widget>[
                SliverPadding(
                  padding: const EdgeInsets.only(top: 6),
                  sliver: SliverToBoxAdapter(
                    // The account, never the filter: narrowing to last week must not change what can be
                    // withdrawn today.
                    child: StatementAccountWidget(
                      summary: statements.summary,
                      currency: _shownCurrency(statements.summary),
                      onCurrency: (String code) => setState(() => _currency = code),
                      onExport: () => _export(statements),
                      isExporting: statements.isExporting,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: LavkooSectionTitleWidget(
                    title: getTranslated('account_entries', context)!,
                    note: getTranslated('the_choice_leaves_the_balance', context),
                    padding: const EdgeInsets.fromLTRB(20, 30, 20, 14),
                  ),
                ),
                SliverToBoxAdapter(child: _filters(context, statements)),
                ..._ledger(context, statements),
              ],
            ),
          );
        },
      ),
    );
  }

  /// The paper on which the lines are written, with what they come to at its head.
  List<Widget> _ledger(BuildContext context, StatementController statements) {
    final List<StatementEntryModel> entries = statements.entries;
    if (entries.isEmpty) {
      return <Widget>[
        SliverToBoxAdapter(child: statements.isLoading ? const LavkooBonesWidget(of: LavkooBones.row, count: 4) : _nothing(context, statements)),
      ];
    }
    final BalanceThreads threads = BalanceThreads(entries);

    return <Widget>[
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
        sliver: DecoratedSliver(
          decoration: LavkooShape.paper(context),
          sliver: SliverMainAxisGroup(slivers: <Widget>[
            SliverToBoxAdapter(child: _headOfTheLedger(context, statements.summary, threads)),
            SliverList.builder(
              itemCount: entries.length,
              itemBuilder: (BuildContext context, int index) {
                if (index == entries.length - 1) _readFurther(statements);

                return AmountsInWidget(
                  currencyCode: entries[index].currencyCode,
                  child: Builder(
                    builder: (_) => StatementLineWidget(
                      entry: entries[index],
                      before: index == 0 ? null : entries[index - 1],
                      line: index,
                      threads: threads,
                    ),
                  ),
                );
              },
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 14)),
          ]),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        sliver: SliverToBoxAdapter(child: _endOfTheLedger(context, statements)),
      ),
    ];
  }

  Widget _headOfTheLedger(BuildContext context, StatementSummaryModel summary, BalanceThreads threads) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? currency = _shownCurrency(summary);
    final Map<String, double?> range = summary.totalsRefused
        ? <String, double?>{
            ...?summary.rangeByCurrency
                .where((StatementCurrencyFiguresModel group) => group.currencyCode == currency)
                .firstOrNull
                ?.figures,
          }
        : <String, double?>{
            'entries': summary.rangeEntries.toDouble(),
            'credits': summary.rangeCredits,
            'debits': summary.rangeDebits,
            'net': summary.rangeNet,
          };
    final List<String> currencies = threads.currencies.where((String code) => code.isNotEmpty).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        InAndOutWidget(
          entries: (range['entries'] ?? 0).round(),
          credits: range['credits'],
          debits: range['debits'],
          net: range['net'],
          written: (double amount) => summary.totalsRefused
              ? PriceConverter.amountOfCurrency(context, amount, currency!)
              : PriceConverter.convertPrice(context, amount),
        ),
        const LavkooDottedLineWidget(),
        Text(getTranslated('the_thread_is_the_balance', context)!,
            style: LavkooType.note.copyWith(fontSize: 13, color: palette.mutedText)),
        if (currencies.length > 1) ...<Widget>[
          const SizedBox(height: 6),
          LavkooKeyWidget(marks: <String, Color>{
            for (final (int index, String code) in currencies.indexed)
              code: index.isEven ? palette.successMark : palette.accent,
          }),
        ],
      ]),
    );
  }

  void _readFurther(StatementController statements) {
    if (!statements.hasMore || statements.whyNotRead(StatementController.furtherLines) != null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => statements.readFurther());
  }

  /// How many of the lines are on the page, or that the next ones are being read.
  Widget _endOfTheLedger(BuildContext context, StatementController statements) {
    if (statements.isLoadingMore) return const LavkooBonesWidget(of: LavkooBones.row, count: 2, padding: EdgeInsets.zero);

    return LavkooUnreadWidget.line(
      why: statements.whyNotRead(StatementController.furtherLines),
      again: statements.readFurther,
      waiting: Text(
        '${statements.entries.length} / ${statements.statement!.totalSize}',
        textAlign: TextAlign.center,
        style: LavkooType.figure(14, color: LavkooPalette.of(context).mutedText),
      ),
    );
  }

  Widget _nothing(BuildContext context, StatementController statements) => LavkooEmptyWidget(
        scene: LavkooScene.receipt,
        title: getTranslated('no_entries_yet', context)!,
        note: getTranslated('no_entries_yet_note', context),
        action: statements.from == null && statements.to == null && statements.entryType == null
            ? null
            : OutlinedButton(
                onPressed: () => statements.getStatement(clearDates: true, clearEntryType: true),
                child: Text(getTranslated('clear', context)!),
              ),
      );

  Widget _filters(BuildContext context, StatementController statements) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      LavkooChoicesWidget<String?>(
        choices: <String?, String>{
          null: getTranslated('all', context) ?? '',
          for (final String type in statements.statement?.entryTypes ?? const <String>[])
            type: getTranslated('ledger_$type', context) ?? type,
        },
        chosen: statements.entryType,
        onChosen: (String? type) =>
            type == null ? statements.getStatement(clearEntryType: true) : statements.getStatement(entryType: type),
      ),
      const SizedBox(height: 4),
      LavkooDaysWidget(
        from: statements.from,
        to: statements.to,
        onPick: () => _pickRange(statements),
        onClear: () => statements.getStatement(clearDates: true),
      ),
    ]);
  }
}
