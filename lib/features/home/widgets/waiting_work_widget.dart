import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_lamp_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_state_mark.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/seller_analytics_controller.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/shop_figures_controller.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/business_analytics_filter_data.dart';
import 'package:syriacosmeticsmanger/features/product/screens/stock_out_product_screen.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What the shop has to do next, in the one lit card of the page: orders to accept, and where there are
/// none, orders to pack. What waits after it stands beside it in the shade.
class WaitingWorkWidget extends StatelessWidget {
  const WaitingWorkWidget({super.key, required this.onOpenOrders});

  final VoidCallback? onOpenOrders;

  static const double _height = LavkooCountPillWidget.height * 2 + _gap;
  static const double _gap = 9;

  @override
  Widget build(BuildContext context) {
    final BusinessAnalyticsFilterDataModel? standing = context
        .select<SellerAnalyticsController, BusinessAnalyticsFilterDataModel?>(
            (SellerAnalyticsController analytics) => analytics.standing);
    final int? soldOut = context.select<ShopFiguresController, int?>(
        (ShopFiguresController figures) => figures.stock?.soldOut);

    if (standing == null) {
      return const LavkooBonesWidget(
          height: _height, padding: EdgeInsets.symmetric(horizontal: 16));
    }
    final List<_Work> works = <_Work>[
      _Work('awaiting_your_acceptance', standing.pending ?? 0, 1),
      _Work('waiting_to_be_packed', standing.confirmed ?? 0, 7),
      _Work('being_packed', standing.processing ?? 0, 2),
    ];
    final int next = works.indexWhere((_Work work) => work.count > 0);
    if (next < 0) return const _NothingWaits();

    final List<Widget> after = <Widget>[
      for (final _Work work in works)
        if (work != works[next])
          LavkooCountPillWidget(
              figure: '${work.count}',
              words: getTranslated(work.words, context)!,
              onTap: () => _open(context, work)),
      if (soldOut != null)
        LavkooCountPillWidget(
            figure: '$soldOut',
            words: getTranslated('products_sold_out', context)!,
            color: soldOut > 0 ? LavkooPalette.of(context).warning : null,
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const StockOutProductScreen()))),
    ];
    final double letters =
        MediaQuery.textScalerOf(context).scale(100).clamp(100, 130) / 100;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: _height * letters,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _gap,
          children: <Widget>[
            Expanded(
              flex: 31,
              child: LavkooLampCardWidget(
                  figure: '${works[next].count}',
                  words: getTranslated(works[next].words, context)!,
                  minHeight: _height * letters,
                  onTap: () => _open(context, works[next])),
            ),
            Expanded(
              flex: 26,
              child: Column(spacing: _gap, children: <Widget>[
                Expanded(child: after.first),
                Expanded(child: after.last),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, _Work work) {
    context.read<OrderController>().setIndex(context, work.list);
    onOpenOrders?.call();
  }
}

class _Work {
  const _Work(this.words, this.count, this.list);

  final String words;
  final int count;

  /// The list of the orders that shows them.
  final int list;
}

class _NothingWaits extends StatelessWidget {
  const _NothingWaits();

  @override
  Widget build(BuildContext context) => LavkooCardWidget(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(children: <Widget>[
          const LavkooStateMark(LavkooState.delivered, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(getTranslated('nothing_waits_for_you', context)!,
                style: LavkooType.label
                    .copyWith(color: LavkooPalette.of(context).text)),
          ),
        ]),
      );
}
