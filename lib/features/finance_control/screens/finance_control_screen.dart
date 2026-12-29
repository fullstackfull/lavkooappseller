import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/finance_control/controllers/finance_control_controller.dart';
import 'package:syriacosmeticsmanger/features/finance_control/domain/models/finance_control_models.dart';
import 'package:syriacosmeticsmanger/features/finance_control/widgets/fee_simulator_part_widget.dart';
import 'package:syriacosmeticsmanger/features/finance_control/widgets/price_floor_part_widget.dart';
import 'package:syriacosmeticsmanger/features/finance_control/widgets/price_history_part_widget.dart';
import 'package:syriacosmeticsmanger/features/finance_control/widgets/reconciliation_part_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What a seller asks about their own money besides the balance: does what was sold add up to what was
/// paid, what would a sale cost, who changed a price, and below which price nothing may be sold. Each has
/// a part of its own, because they are asked one at a time.
class FinanceControlScreen extends StatefulWidget {
  const FinanceControlScreen({super.key});

  @override
  State<FinanceControlScreen> createState() => _FinanceControlScreenState();
}

class _FinanceControlScreenState extends State<FinanceControlScreen> with SingleTickerProviderStateMixin {
  late final TabController _parts = TabController(length: 4, vsync: this);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => Provider.of<FinanceControlController>(context, listen: false).load(),
    );
  }

  @override
  void dispose() {
    _parts.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('money_and_pricing', context)),
      body: Column(children: <Widget>[
        const SizedBox(height: 6),
        AnimatedBuilder(
          animation: _parts,
          builder: (BuildContext context, _) => LavkooChoicesWidget<int>(
            choices: <int, String>{
              0: getTranslated('does_it_add_up', context)!,
              1: getTranslated('fee_simulator', context)!,
              2: getTranslated('price_history', context)!,
              3: getTranslated('price_floor', context)!,
            },
            chosen: _parts.index,
            onChosen: _parts.animateTo,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Consumer<FinanceControlController>(
            builder: (BuildContext context, FinanceControlController finance, _) =>
                TabBarView(controller: _parts, children: <Widget>[
              _reconciliation(context, finance),
              FeeSimulatorPartWidget(finance: finance),
              _priceHistory(context, finance),
              _priceFloor(context, finance),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _reconciliation(BuildContext context, FinanceControlController finance) {
    final ReconciliationModel? report = finance.reconciliation;
    if (report == null) return _notHere(context, finance, 'reconciliation', 'nothing_to_reconcile_yet');

    return RefreshIndicator(onRefresh: finance.load, child: ReconciliationPartWidget(report: report));
  }

  Widget _priceHistory(BuildContext context, FinanceControlController finance) => finance.priceChanges.isEmpty
      ? _notHere(context, finance, 'changes', 'no_price_changes_recorded_yet')
      : PriceHistoryPartWidget(changes: finance.priceChanges);

  Widget _priceFloor(BuildContext context, FinanceControlController finance) {
    final PricingPolicyModel? policy = finance.pricingPolicy;

    return policy == null
        ? _notHere(context, finance, 'policy', 'nothing_to_reconcile_yet')
        : PriceFloorPartWidget(finance: finance, policy: policy);
  }

  /// Being read, not to be read, or nothing there.
  Widget _notHere(BuildContext context, FinanceControlController finance, String part, String nothing) {
    if (finance.isLoading) {
      return const Align(
          alignment: Alignment.topCenter,
          child: LavkooBonesWidget(of: LavkooBones.stage, height: 260, padding: EdgeInsets.fromLTRB(20, 12, 20, 0)));
    }
    final String? why = finance.whyNotRead(part);

    return why == null
        ? Center(child: LavkooEmptyWidget(scene: LavkooScene.receipt, title: getTranslated(nothing, context)!))
        : LavkooUnreadWidget(why: why, again: finance.load);
  }
}
