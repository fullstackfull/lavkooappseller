import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_chip_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_swipe_hint_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lazy_paginated_list_view.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/seller_analytics_controller.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/order_card_widget.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/order_road_widget.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/parcel_labels_button_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_list_filter_bottomsheet_widget.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_labeled_action.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

/// Every order of the shop: the road they all come along at the head of the page, and under it those that stand at the
/// stop that was pressed, the newest first and day by day.
class OrderScreen extends StatefulWidget {
  final bool isBacButtonExist;
  final bool fromHome;

  /// Whether the market label is part of the title area: as the shop says when nothing is given.
  final bool? storefrontsEnabled;
  const OrderScreen({
    super.key,
    this.isBacButtonExist = false,
    this.fromHome = false,
    this.storefrontsEnabled,
  });

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _readAgain(OrderController order) {
    final SellerAnalyticsController? counts =
        context.read<SellerAnalyticsController?>();

    return Future.wait(<Future<void>>[
      order.readAgain(),
      if (counts != null) counts.readStanding(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(
        title: getTranslated('my_order', context),
        isBackButtonExist: widget.isBacButtonExist,
        isAction: true,
        isFilter: true,
        widget: MarketLabeledAction(enabled: widget.storefrontsEnabled, action: const _FilterButton()),
      ),
      body: Consumer<OrderController>(
        builder: (BuildContext context, OrderController order, _) {
          final List<Order>? orders = order.orderModel?.orders;

          return Column(children: <Widget>[
            SizedBox(
              width: double.infinity,
              child: OrderRoadWidget(
                chosen: order.orderTypeIndex,
                standing: context.watch<SellerAnalyticsController?>()?.standing,
                onChosen: (int index) => order.setIndex(context, index),
              ),
            ),
            Expanded(
              child: orders == null
                  ? LavkooUnreadWidget(
                      why: order.whyNotRead(),
                      again: () => order.getOrderList(
                          context, 1, order.orderType, order.filterModel),
                      waiting: const OrderShimmer(),
                    )
                  : RefreshIndicator(
                      onRefresh: () => _readAgain(order),
                      child: orders.isEmpty
                          ? _NoOrders(order: order)
                          : _list(order, orders),
                    ),
            ),
          ]);
        },
      ),
    );
  }

  Widget _list(OrderController order, List<Order> orders) =>
      LazyPaginatedListView(
        scrollController: _scroll,
        totalSize: order.orderModel?.totalSize,
        offset: int.tryParse('${order.orderModel!.offset}'),
        itemCount: orders.length,
        padding:
            const EdgeInsets.only(bottom: Dimensions.floatingNavClearance),
        onPaginate: (int offset) => order.getOrderList(
            context, offset, order.orderType, order.filterModel,
            reload: false),
        header: _ListHead(order: order),
        itemBuilder: (BuildContext context, int index) {
          final DateTime? day = _dayOf(orders[index]);
          final bool startsADay = day != null &&
              (index == 0 || day != _dayOf(orders[index - 1]));

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (startsADay) _Day(day: day, isFirst: index == 0),
              OrderCardWidget(
                  key: ValueKey<int?>(orders[index].id), order: orders[index]),
            ],
          ).animateListEntrance(index);
        },
      );

  DateTime? _dayOf(Order order) {
    final DateTime? made = DateTime.tryParse(order.createdAt ?? '')?.toLocal();
    return made == null ? null : DateUtils.dateOnly(made);
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton();

  @override
  Widget build(BuildContext context) => Badge(
        isLabelVisible: context
            .select((OrderController orders) => orders.isFilterActive),
        smallSize: 9,
        child: LavkooIconButtonWidget(
          icon: Icons.tune_rounded,
          label: getTranslated('filter_data', context) ?? '',
          onTap: () => showLavkooSheet<void>(
              context, (_) => const OrderListFilterBottomSheet()),
        ),
      );
}

/// How many there are, how they are laid, what a swipe does, and the way out of a filter.
class _ListHead extends StatelessWidget {
  const _ListHead({required this.order});

  final OrderController order;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        LavkooSwipeHintWidget(
          list: OrderCardWidget.list,
          words: getTranslated('swipe_an_order', context)!,
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: LavkooFairLineWidget(
            words: Text(
                Counted.orders
                    .inWords(context, order.orderModel?.totalSize ?? 0),
                style: LavkooType.title.copyWith(color: palette.text)),
            figure: order.isFilterActive
                ? _FilterIsOn(order: order)
                : Text(getTranslated('latest_first', context)!,
                    style:
                        LavkooType.small.copyWith(color: palette.mutedText)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
          child: ParcelLabelsButtonWidget(
              orders: order.orderModel?.orders ?? const <Order>[]),
        ),
      ],
    );
  }
}

class _FilterIsOn extends StatelessWidget {
  const _FilterIsOn({required this.order});

  final OrderController order;

  @override
  Widget build(BuildContext context) => LavkooChipWidget(
        icon: Icons.close_rounded,
        label: getTranslated('filter_is_on', context)!,
        does: getTranslated('clear_filter', context),
        isChosen: null,
        onTap: order.resetFilters,
      );
}

/// A day of the list. The line beside it is the day itself, down to the last order of it.
class _Day extends StatelessWidget {
  const _Day({required this.day, required this.isFirst});

  final DateTime day;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(20, isFirst ? 14 : 18, 20, 10),
      child: Row(children: <Widget>[
        Semantics(
          header: true,
          child: Text(DayNames.near(context, day),
              style: LavkooType.label
                  .copyWith(fontWeight: FontWeight.w800, color: palette.secondText)),
        ),
        const SizedBox(width: 12),
        Expanded(child: Divider(height: 1, color: palette.border)),
      ]),
    );
  }
}

/// Nothing stands here: because of a filter, because everything was accepted, or because nothing came yet.
class _NoOrders extends StatelessWidget {
  const _NoOrders({required this.order});

  final OrderController order;

  @override
  Widget build(BuildContext context) => CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: <Widget>[
          SliverFillRemaining(hasScrollBody: false, child: _why(context)),
        ],
      );

  Widget _why(BuildContext context) {
    if (order.isFilterActive) {
      return LavkooEmptyWidget(
        scene: LavkooScene.searchNone,
        title: getTranslated('no_order_fits_the_filter', context)!,
        action: OutlinedButton(
            onPressed: order.resetFilters,
            child: Text(getTranslated('clear_filter', context)!)),
      );
    }
    return switch (order.orderType) {
      'all' =>
        const NoDataScreen(title: 'no_order_found', scene: LavkooScene.bagEmpty),
      'pending' => LavkooEmptyWidget(
          scene: LavkooScene.bell,
          title: getTranslated('no_orders_wait_for_you', context)!,
          note: getTranslated('no_orders_wait_for_you_note', context)),
      _ => LavkooEmptyWidget(
          scene: LavkooScene.parcelOpen,
          title: getTranslated('no_orders_stand_here', context)!),
    };
  }
}

class OrderShimmer extends StatelessWidget {
  const OrderShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      physics: NeverScrollableScrollPhysics(),
      child: LavkooBonesWidget(
          height: 168, count: 5, padding: EdgeInsets.fromLTRB(16, 20, 16, 0)),
    );
  }
}
