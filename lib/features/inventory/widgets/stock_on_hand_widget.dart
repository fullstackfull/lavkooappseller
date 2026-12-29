import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottle_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_vessel_widget.dart';
import 'package:syriacosmeticsmanger/features/inventory/domain/models/inventory_models.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How much there is, before anything else is read. For the shop every piece it has, and three bottles that stand for
/// the products with enough, with little and with nothing left; for one product its own bottle, as full as it is.
class StockOnHandWidget extends StatelessWidget {
  const StockOnHandWidget.ofShop({
    super.key,
    required InventoryOverviewModel this.overview,
  })  : product = null,
        left = 0,
        limit = null;

  const StockOnHandWidget.ofProduct({
    super.key,
    required int this.product,
    required this.left,
    required this.limit,
  }) : overview = null;

  final InventoryOverviewModel? overview;
  final int? product;
  final int left;

  /// How many pieces are called few, where that is known.
  final int? limit;

  @override
  Widget build(BuildContext context) => LavkooStageWidget(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        child: Builder(
            builder: (BuildContext context) => overview == null
                ? _ofProduct(context)
                : _ofShop(context, overview!)),
      );

  Widget _ofProduct(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LavkooLevel state = LavkooVesselWidget.stateOf(left, limit ?? 0);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(getTranslated('current_stock', context)!,
                  style: LavkooType.label.copyWith(color: palette.secondText)),
              LavkooCountWidget(left.grouped, size: 66),
              const SizedBox(height: 4),
              Text(getTranslated(_wordOf(state), context)!,
                  style: LavkooType.label
                      .copyWith(color: _colourOf(state, palette))),
              if (limit != null) ...<Widget>[
                const SizedBox(height: 14),
                Text(
                    '${getTranslated('low_stock_threshold', context)} \u2066$limit\u2069',
                    style: LavkooType.note.copyWith(color: palette.mutedText)),
              ],
            ],
          ),
        ),
        const SizedBox(width: 20),
        LavkooVesselWidget(
            product: product, left: left, limit: limit ?? 0, height: 148),
        const SizedBox(width: 10),
      ],
    );
  }

  Widget _ofShop(BuildContext context, InventoryOverviewModel overview) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int enough =
        overview.products - overview.runningLow - overview.outOfStock;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(getTranslated('units_on_hand', context)!,
            style: LavkooType.label.copyWith(color: palette.secondText)),
        LavkooCountWidget(overview.unitsOnHand.grouped, size: 58),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _StandsFor(
                bottle: LavkooBottle.square,
                level: .86,
                state: LavkooLevel.plenty,
                count: enough),
            _StandsFor(
                bottle: LavkooBottle.round,
                level: .22,
                state: LavkooLevel.low,
                count: overview.runningLow),
            _StandsFor(
                bottle: LavkooBottle.drop,
                level: 0,
                state: LavkooLevel.gone,
                count: overview.outOfStock),
          ],
        ),
        Divider(height: 33, color: palette.border),
        LavkooFactWidget(
            name: getTranslated('products', context)!,
            value: '${overview.products}'),
        if (overview.lowStockThreshold != null)
          LavkooFactWidget(
              name: getTranslated('low_stock_threshold', context)!,
              value: '${overview.lowStockThreshold}'),
        LavkooFactWidget(
            name: getTranslated('movements_recorded', context)!,
            value: '${overview.movementsRecorded}'),
      ],
    );
  }
}

String _wordOf(LavkooLevel state) => switch (state) {
      LavkooLevel.plenty => 'stock_enough',
      LavkooLevel.low => 'running_low',
      LavkooLevel.gone => 'out_of_stock',
    };

Color _colourOf(LavkooLevel state, LavkooPalette palette) => switch (state) {
      LavkooLevel.plenty => palette.success,
      LavkooLevel.low || LavkooLevel.gone => palette.warning,
    };

/// A bottle that stands for all products in one state, with how many they are.
class _StandsFor extends StatelessWidget {
  const _StandsFor({
    required this.bottle,
    required this.level,
    required this.state,
    required this.count,
  });

  final LavkooBottle bottle;
  final double level;
  final LavkooLevel state;
  final int count;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Expanded(
      child: MergeSemantics(
        child: Column(children: <Widget>[
          LavkooBottleWidget(
              bottle: bottle, level: level, state: state, height: 78),
          Container(
              height: 1.5,
              margin: const EdgeInsets.only(bottom: 10),
              color: palette.strongBorder),
          LavkooFigureText(count.grouped,
              size: 28, color: count == 0 ? palette.mutedText : palette.text),
          const SizedBox(height: 2),
          Text(getTranslated(_wordOf(state), context)!,
              textAlign: TextAlign.center,
              style: LavkooType.small.copyWith(
                  color: count == 0
                      ? palette.mutedText
                      : _colourOf(state, palette))),
        ]),
      ),
    );
  }
}
