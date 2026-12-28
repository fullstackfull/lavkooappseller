import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/data/model/currency_figures.dart';
import 'package:syriacosmeticsmanger/features/finance_control/controllers/finance_control_controller.dart';
import 'package:syriacosmeticsmanger/features/finance_control/domain/models/finance_control_models.dart';
import 'package:syriacosmeticsmanger/features/storefront/market_money.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_main_figure_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_night_panel_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';

/// Three questions a seller could not previously ask about their own money.
///
/// Does what I sold add up to what I was paid; what would this sale cost me;
/// who changed this price. Kept together because they are the same subject and
/// a seller checking one usually wants another, and kept in tabs because they
/// are asked one at a time.
class FinanceControlScreen extends StatefulWidget {
  const FinanceControlScreen({super.key});

  @override
  State<FinanceControlScreen> createState() => _FinanceControlScreenState();
}

class _FinanceControlScreenState extends State<FinanceControlScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 4, vsync: this);

  final TextEditingController _price = TextEditingController();
  final TextEditingController _quantity = TextEditingController(text: '1');
  final TextEditingController _discount = TextEditingController();

  final TextEditingController _minMargin = TextEditingController();
  final TextEditingController _minPrice = TextEditingController();

  /// Filled from the server the first time the policy arrives, and never again:
  /// re-filling on every rebuild would fight the seller while they type.
  bool _floorFieldsSeeded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => Provider.of<FinanceControlController>(context, listen: false).load(),
    );
  }

  @override
  void dispose() {
    _tabs.dispose();
    _price.dispose();
    _quantity.dispose();
    _discount.dispose();
    _minMargin.dispose();
    _minPrice.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('money_and_pricing', context)),
      body: Column(children: [
        const SizedBox(height: 6),
        AnimatedBuilder(
          animation: _tabs,
          builder: (BuildContext context, _) => LavkooChoicesWidget<int>(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            choices: <int, String>{
              0: getTranslated('does_it_add_up', context) ?? '',
              1: getTranslated('fee_simulator', context) ?? '',
              2: getTranslated('price_history', context) ?? '',
              3: getTranslated('price_floor', context) ?? '',
            },
            chosen: _tabs.index,
            onChosen: _tabs.animateTo,
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: Consumer<FinanceControlController>(
            builder: (context, finance, _) => TabBarView(controller: _tabs, children: [
              _reconciliation(context, finance),
              _simulator(context, finance),
              _priceHistory(context, finance),
              _priceFloor(context, finance),
            ]),
          ),
        ),
      ]),
    );
  }

  /// The floor under the seller's own prices.
  ///
  /// Two honest states the screen refuses to smooth over: a floor switched on
  /// with nothing in it refuses nothing, and a margin floor over a catalogue
  /// with no recorded costs can speak about none of it. Both look like working
  /// protection from the toggle alone, which is exactly why they are said out
  /// loud.
  Widget _priceFloor(BuildContext context, FinanceControlController finance) {
    if (finance.isLoading && finance.pricingPolicy == null) {
      return _spinner(context);
    }

    final PricingPolicyModel? policy = finance.pricingPolicy;

    if (policy == null) {
      return _unread(finance, 'policy') ?? _message(context, 'nothing_to_reconcile_yet');
    }

    if (!_floorFieldsSeeded) {
      _minMargin.text = policy.minMarginPercent?.toString() ?? '';
      _minPrice.text = policy.minPrice?.toString() ?? '';
      _floorFieldsSeeded = true;
    }

    return Column(children: [
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            LavkooCardWidget(
              margin: const EdgeInsets.only(bottom: 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _quiet(context, getTranslated('a_price_below_this_is_refused_before_it_is_saved', context)),
                const SizedBox(height: 18),
                TextField(
                  controller: _minPrice,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: MarketMoney.inputFormatters(),
                  style: _typed(context),
                  decoration: _numberDecoration(context, 'never_sell_below_this_price'),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _minMargin,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: _typed(context),
                  decoration: _numberDecoration(context, 'minimum_margin_over_cost_percent',
                      note: 'only_applies_to_products_with_a_recorded_cost'),
                ),
                const SizedBox(height: 10),
                _quiet(context, '${policy.productsWithACost} / ${policy.productsTotal} '
                    '${getTranslated('products_have_a_recorded_cost', context) ?? ''}'),
              ]),
            ),
            LavkooCardWidget(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: policy.enforce,
                title: Text(
                  getTranslated('enforce_this_floor', context) ?? '',
                  style: robotoMedium.copyWith(fontSize: 15, color: LavkooPalette.of(context).text),
                ),
                subtitle: _quiet(context, getTranslated('applies_to_your_own_edits_bulk_changes_and_rules', context)),
                onChanged: (on) => finance.savePricingPolicy(
                  minMarginPercent: double.tryParse(_minMargin.text),
                  minPrice: double.tryParse(_minPrice.text),
                  enforce: on,
                ),
              ),
            ),
            if (policy.onButEmpty)
              _floorWarning(context, 'this_floor_is_on_but_has_nothing_in_it'),
            if (policy.marginCoversNothing)
              _floorWarning(context, 'none_of_your_products_have_a_recorded_cost'),
          ],
        ),
      ),
      LavkooBottomBarWidget(children: [
        CustomButtonWidget(
          isLoading: finance.isSavingPolicy,
          btnTxt: getTranslated('save', context) ?? '',
          onTap: () {
            finance.savePricingPolicy(
              minMarginPercent: double.tryParse(_minMargin.text),
              minPrice: double.tryParse(_minPrice.text),
              enforce: policy.enforce,
            );
          },
        ),
      ]),
    ]);
  }

  Widget _floorWarning(BuildContext context, String key) => LavkooNoticeWidget(
        icon: Icons.warning_amber_rounded,
        margin: const EdgeInsets.only(top: 12),
        color: LavkooPalette.of(context).warning,
        child: Text(getTranslated(key, context) ?? ''),
      );

  Widget _quiet(BuildContext context, String? words) => Text(words ?? '',
      style: robotoRegular.copyWith(fontSize: 13, height: 1.5, color: LavkooPalette.of(context).mutedText));

  Widget _reconciliation(BuildContext context, FinanceControlController finance) {
    if (finance.isLoading && finance.reconciliation == null) {
      return _spinner(context);
    }

    final ReconciliationModel? report = finance.reconciliation;
    if (report == null) {
      return _unread(finance, 'reconciliation') ?? _message(context, 'nothing_to_reconcile_yet');
    }

    return RefreshIndicator(
      onRefresh: () => finance.load(),
      color: Theme.of(context).cardColor,
      backgroundColor: Theme.of(context).primaryColor,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          LavkooNightPanelWidget(
            margin: EdgeInsets.zero,
            child: Builder(builder: (BuildContext context) {
              final LavkooPalette night = LavkooPalette.of(context);

              final String period = DayNames.dateOnly(report.from) == null || DayNames.dateOnly(report.to) == null
                  ? '${report.from} — ${report.to}'
                  : DayNames.range(context, DayNames.dateOnly(report.from)!, DayNames.dateOnly(report.to)!);

              // Two currencies have no total, and a refusal is never written as 0.00.
              if (report.totalsRefused) {
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (final (int place, CurrencyFiguresModel group) in report.creditedByCurrency.indexed) ...[
                    if (place > 0) const SizedBox(height: 12),
                    LavkooMainFigureWidget(
                      name: place == 0 ? getTranslated('paid_into_your_balance', context) ?? '' : group.currencyCode,
                      value: _figureOf(context, group, 'amount'),
                      note: place == report.creditedByCurrency.length - 1 ? period : null,
                    ),
                  ],
                  const SizedBox(height: 14),
                  Text(getTranslated(report.totalsRefusedBecause!, context) ?? report.totalsRefusedBecause!,
                      style: robotoMedium.copyWith(fontSize: 14, color: night.text)),
                ]);
              }

              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                LavkooMainFigureWidget(
                  name: getTranslated('paid_into_your_balance', context) ?? '',
                  value: PriceConverter.convertPrice(context, report.credited.amount),
                  note: period,
                ),
                const SizedBox(height: 14),
                Row(children: [
                  Icon(report.reconciles ? Icons.verified_outlined : Icons.warning_amber_rounded,
                      size: 20, color: report.reconciles ? night.success : night.warning),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      getTranslated(
                              report.reconciles ? 'everything_adds_up' : 'something_does_not_add_up',
                              context) ??
                          '',
                      style: robotoMedium.copyWith(fontSize: 14, color: night.text),
                    ),
                  ),
                ]),
              ]);
            }),
          ),
          const SizedBox(height: 12),
          // The chain, in the order it happens. Reading it top to bottom is how
          // a seller sees which hand-off dropped their money.
          if (report.totalsRefused)
            for (final String code in report.currencies) _wayOf(context, report, code)
          else LavkooGroupWidget(
            title: getTranslated('the_way_of_your_money', context)!,
            child: Column(children: [
              _stage(context, 'you_delivered', report.delivered.lines,
                  PriceConverter.convertPrice(context, report.delivered.gross)),
              _stage(
                context,
                'marketplace_recorded',
                report.recorded.lines,
                report.recorded.isRecorded
                    ? PriceConverter.convertPrice(context, report.recorded.net)
                    : getTranslated('not_recorded_yet', context) ?? '',
              ),
              _stage(context, 'paid_into_your_balance', report.credited.entries,
                  PriceConverter.convertPrice(context, report.credited.amount), isLast: true),
            ]),
          ),

          if (report.linesWithoutEarning.count > 0)
            _gap(context, 'delivered_but_not_recorded', report.linesWithoutEarning, 'order', hasAmount: !report.totalsRefused),
          if (report.earningsWithoutCredit.count > 0)
            _gap(context, 'recorded_but_not_paid_in', report.earningsWithoutCredit, 'order_id', hasAmount: !report.totalsRefused),
        ],
      ),
    );
  }

  /// The three hand-offs of one currency, where the period holds more than one.
  Widget _wayOf(BuildContext context, ReconciliationModel report, String code) {
    CurrencyFiguresModel of(List<CurrencyFiguresModel> side) =>
        side.where((CurrencyFiguresModel group) => group.currencyCode == code).firstOrNull ?? CurrencyFiguresModel(currencyCode: code);
    final CurrencyFiguresModel delivered = of(report.deliveredByCurrency);
    final CurrencyFiguresModel recorded = of(report.recordedByCurrency);
    final CurrencyFiguresModel credited = of(report.creditedByCurrency);

    return LavkooGroupWidget(
      title: '${getTranslated('the_way_of_your_money', context)!} · $code',
      child: Column(children: [
        _stage(context, 'you_delivered', (delivered['lines'] ?? 0).toInt(), _figureOf(context, delivered, 'gross')),
        _stage(context, 'marketplace_recorded', (recorded['lines'] ?? 0).toInt(),
            report.recorded.isRecorded ? _figureOf(context, recorded, 'net') : getTranslated('not_recorded_yet', context) ?? ''),
        _stage(context, 'paid_into_your_balance', (credited['entries'] ?? 0).toInt(), _figureOf(context, credited, 'amount'), isLast: true),
      ]),
    );
  }

  String _figureOf(BuildContext context, CurrencyFiguresModel group, String name) =>
      group[name] == null ? '—' : PriceConverter.amountOfCurrency(context, group[name]!, group.currencyCode);

  /// One hand-off of the money: a dot on the line that joins it to the next, how many lines of an order
  /// went through it and what they came to.
  Widget _stage(BuildContext context, String label, int count, String amount, {bool isLast = false}) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Column(children: [
          const SizedBox(height: 5),
          Icon(Icons.circle, size: 11, color: palette.primary),
          if (!isLast) Expanded(child: VerticalDivider(width: 11, thickness: 1.5, color: palette.border)),
        ]),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(getTranslated(label, context) ?? label,
                  style: robotoMedium.copyWith(fontSize: 14.5, color: palette.text)),
              _quiet(context, '$count ${getTranslated('order_lines', context)}'),
            ]),
          ),
        ),
        const SizedBox(width: 12),
        Text(amount, style: robotoBold.copyWith(fontSize: 15.5, color: palette.text)),
      ]),
    );
  }

  Widget _gap(BuildContext context, String label, ReconciliationGap gap, String idKey, {required bool hasAmount}) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooGroupWidget(
      title: getTranslated(label, context) ?? label,
      trailing: LavkooPillWidget(text: '${gap.count}', color: palette.warning),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (hasAmount) ...[
          Text(PriceConverter.convertPrice(context, gap.amount),
              style: robotoBold.copyWith(fontSize: 19, color: palette.warning)),
          const SizedBox(height: 6),
        ],
        // The sample is what makes the number checkable rather than
        // believable: every row names an order the seller can go and look at.
        ...gap.sample.map((row) => LavkooFactWidget(
              name: '#${row['order_id'] ?? row[idKey] ?? ''}',
              value: row['amount'] == null
                  ? DayNames.day(context, row['created_at'])
                  : PriceConverter.convertPrice(context, double.tryParse('${row['amount']}') ?? 0),
            )),
      ]),
    );
  }

  Widget _simulator(BuildContext context, FinanceControlController finance) {
    return Column(children: [
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            LavkooCardWidget(
              margin: const EdgeInsets.only(bottom: 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _quiet(context, getTranslated('fee_simulator_explained', context)),
                const SizedBox(height: 18),
                _numberField(context, _price, 'price_you_are_considering', isMoney: true),
                const SizedBox(height: 14),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(flex: 2, child: _numberField(context, _quantity, 'quantity')),
                  const SizedBox(width: 12),
                  Expanded(flex: 3, child: _numberField(context, _discount, 'your_discount_optional', isMoney: true)),
                ]),
              ]),
            ),
            if (finance.isSimulating)
              const LavkooBonesWidget(count: 1, height: 160, padding: EdgeInsets.zero)
            else if (finance.simulation != null)
              _simulationResult(context, finance.simulation!),
          ],
        ),
      ),
      LavkooBottomBarWidget(children: [
        CustomButtonWidget(
          isLoading: finance.isSimulating,
          btnTxt: getTranslated('work_it_out', context) ?? '',
          onTap: () => _runSimulation(finance),
        ),
      ]),
    ]);
  }

  Widget _simulationResult(BuildContext context, FeeSimulationModel result) => LavkooNightPanelWidget(
        margin: EdgeInsets.zero,
        child: Builder(builder: (BuildContext context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LavkooMainFigureWidget(
              name: getTranslated('you_receive', context) ?? '',
              value: PriceConverter.convertPrice(context, result.sellerReceives),
              note: result.effectiveRatePercent == null
                  // A percentage of nothing is undefined, not nought per cent.
                  ? (getTranslated('no_rate_to_show_on_a_free_line', context) ?? '')
                  : '${getTranslated('effective_rate', context) ?? ''}: ${result.effectiveRatePercent}%'
                      '${result.ruleLabel == null ? '' : ' · ${result.ruleLabel}'}',
            ),
            const Divider(height: 26),
            LavkooFactWidget(
                name: '${getTranslated('customer_pays', context) ?? ''} × ${result.quantity}',
                value: PriceConverter.convertPrice(context, result.gross)),
            if (result.discountPerUnit > 0)
              LavkooFactWidget(
                  name: getTranslated('your_discount', context) ?? '',
                  value: '\u2066- ${PriceConverter.convertPrice(context, result.discountPerUnit * result.quantity)}\u2069'),
            LavkooFactWidget(
                name: getTranslated('marketplace_commission', context) ?? '',
                value: '\u2066- ${PriceConverter.convertPrice(context, result.commissionAmount)}\u2069'),
            const SizedBox(height: 10),
            // Named rather than estimated. A plausible number a seller prices
            // against is worse than an honest gap.
            _quiet(
              context,
              '${getTranslated('not_included', context) ?? ''}: '
              '${result.excludes.map((key) => getTranslated('excludes_$key', context) ?? key).join(', ')}',
            ),
          ],
        )),
      );

  Widget _priceHistory(BuildContext context, FinanceControlController finance) {
    if (finance.isLoading && finance.priceChanges.isEmpty) {
      return _spinner(context);
    }

    if (finance.priceChanges.isEmpty) {
      return _unread(finance, 'changes') ?? _message(context, 'no_price_changes_recorded_yet');
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      itemCount: finance.priceChanges.length,
      itemBuilder: (context, index) => _priceChange(context, finance.priceChanges[index]),
    );
  }

  Widget _priceChange(BuildContext context, PriceChangeModel change) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool up = change.delta > 0;
    final Color color = change.isFirstPrice ? palette.mutedText : (up ? palette.success : palette.warning);

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      corner: 20,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(
          change.isFirstPrice
              ? Icons.flag_outlined
              : (up ? Icons.trending_up_rounded : Icons.trending_down_rounded),
          size: 22,
          color: color,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(PriceConverter.convertPrice(context, change.newPrice),
                style: robotoBold.copyWith(fontSize: 16, color: palette.text)),
            if (change.isFirstPrice)
              // Not a change from nothing: the first price a product was
              // ever given is a different fact.
              _quiet(context, getTranslated('first_price', context))
            else
              Text(PriceConverter.convertPrice(context, change.previousPrice ?? 0),
                  style: robotoRegular.copyWith(
                      fontSize: 13, color: palette.mutedText, decoration: TextDecoration.lineThrough)),
            _quiet(
              context,
              '${getTranslated('price_source_${change.source}', context) ?? change.source}'
              '${change.reason == null || change.reason!.isEmpty ? '' : ' · ${change.reason}'}'
              '${change.actorName == null ? '' : ' · ${change.actorName}'}',
            ),
          ]),
        ),
        const SizedBox(width: 12),
        if (change.createdAt != null) _quiet(context, DayNames.day(context, change.createdAt)),
      ]),
    );
  }

  Widget _numberField(BuildContext context, TextEditingController controller, String label, {bool isMoney = false}) =>
      TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: (isMoney ? MarketMoney.inputFormatters() : null) ?? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
        style: _typed(context),
        decoration: _numberDecoration(context, label),
      );

  TextStyle _typed(BuildContext context) =>
      robotoMedium.copyWith(fontSize: 16, color: LavkooPalette.of(context).text);

  InputDecoration _numberDecoration(BuildContext context, String label, {String? note}) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return InputDecoration(
      labelText: getTranslated(label, context) ?? label,
      labelStyle: robotoRegular.copyWith(fontSize: 14, color: palette.mutedText),
      helperText: note == null ? null : getTranslated(note, context),
      helperMaxLines: 2,
      helperStyle: robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText),
      filled: true,
      fillColor: palette.surface,
      enabledBorder: LavkooShape.field(palette.border),
      focusedBorder: LavkooShape.field(palette.primary, 1.6),
    );
  }

  Widget _spinner(BuildContext context) => const Align(
      alignment: Alignment.topCenter,
      child: LavkooBonesWidget(height: 150, count: 3, padding: EdgeInsets.all(16)));

  Widget? _unread(FinanceControlController finance, String part) => finance.whyNotRead(part) == null
      ? null
      : LavkooUnreadWidget(why: finance.whyNotRead(part), again: finance.load);

  Widget _message(BuildContext context, String key) =>
      Center(child: LavkooEmptyWidget(scene: LavkooScene.receipt, title: getTranslated(key, context) ?? ''));

  void _runSimulation(FinanceControlController finance) {
    finance.simulate({
      'unit_price': _price.text.trim(),
      'quantity': _quantity.text.trim().isEmpty ? '1' : _quantity.text.trim(),
      if (_discount.text.trim().isNotEmpty) 'discount': _discount.text.trim(),
      if (_discount.text.trim().isNotEmpty) 'discount_type': 'flat',
    });
  }
}
