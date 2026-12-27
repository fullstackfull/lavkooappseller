 import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lazy_paginated_list_view.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_list_filter_bottomsheet_widget.dart';
import 'package:syriacosmeticsmanger/features/storefront/storefront_config.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_labeled_action.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/home/widgets/order_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';


class OrderScreen extends StatefulWidget {
  final bool isBacButtonExist;
  final bool fromHome;

  /// Whether the market label is part of the title area: only in a build with storefronts on.
  final bool storefrontsEnabled;
  const OrderScreen({super.key, this.isBacButtonExist = false, this.fromHome = false, this.storefrontsEnabled = StorefrontConfig.enabled});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  ScrollController scrollController = ScrollController();


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(
        title: getTranslated('my_order', context),
        isBackButtonExist: widget.isBacButtonExist,
        isAction: true, isFilter: true,
        widget: MarketLabeledAction(enabled: widget.storefrontsEnabled, action: Consumer<OrderController>(
          builder: (context, orderController, _) => Badge(
            isLabelVisible: orderController.isFilterActive,
            smallSize: 9,
            backgroundColor: LavkooPalette.of(context).error,
            child: LavkooIconButtonWidget(
              icon: Icons.tune_rounded,
              label: getTranslated('filter_data', context) ?? '',
              onTap: () => showLavkooSheet(context, (builder) => const OrderListFilterBottomSheet()),
            ),
          ),
        )),
      ),

      body: Consumer<OrderController>(builder: (context, order, child) {
        final List<Order>? orders = order.orderModel?.orders;

        return Column(children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: LavkooChoicesWidget<int>(
              choices: <int, String>{
                0: getTranslated('all', context)!,
                1: getTranslated('pending', context)!,
                7: getTranslated('confirmed', context)!,
                2: getTranslated('processing', context)!,
                8: getTranslated('out_for_delivery', context)!,
                3: getTranslated('delivered', context)!,
                4: getTranslated('returned', context)!,
                5: getTranslated('failed', context)!,
                6: getTranslated('cancelled', context)!,
              },
              chosen: order.orderTypeIndex,
              onChosen: (int index) => order.setIndex(context, index),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
          ),
          Expanded(
            child: orders == null
                ? LavkooUnreadWidget(
                    why: order.whyNotRead(),
                    again: () => order.getOrderList(context, 1, order.orderType, order.filterModel),
                    waiting: const OrderShimmer(),
                  )
                : orders.isEmpty
                    ? const NoDataScreen(title: 'no_order_found', scene: LavkooScene.bagEmpty)
                    : _list(context, order, orders),
          ),
        ]);
      }),
    );
  }

  Widget _list(BuildContext context, OrderController order, List<Order> orders) {
    return RefreshIndicator(
      onRefresh: () => order.getOrderList(context, 1, order.orderType, order.filterModel),
      child: LazyPaginatedListView(
        scrollController: scrollController,
        totalSize: order.orderModel?.totalSize,
        offset: int.tryParse(order.orderModel!.offset.toString()),
        itemCount: orders.length,
        padding: const EdgeInsets.only(bottom: Dimensions.floatingNavClearance),
        onPaginate: (int offset) async {
          await order.getOrderList(context, offset, order.orderType, order.filterModel, reload: false);
        },
        itemBuilder: (BuildContext context, int index) {
          final DateTime? day = _dayOf(orders[index]);
          final bool startsADay = day != null && (index == 0 || day != _dayOf(orders[index - 1]));

          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            if (startsADay) Padding(
              padding: EdgeInsets.fromLTRB(20, index == 0 ? 0 : 14, 20, 8),
              child: Semantics(header: true, child: Text(_nameOf(context, day),
                style: robotoMedium.copyWith(fontSize: 13.5, color: LavkooPalette.of(context).mutedText))),
            ),
            OrderWidget(orderModel: orders[index], index: index),
          ]).animateListEntrance(index);
        },
      ),
    );
  }

  DateTime? _dayOf(Order order) {
    final DateTime? made = DateTime.tryParse(order.createdAt ?? '')?.toLocal();
    return made == null ? null : DateUtils.dateOnly(made);
  }

  String _nameOf(BuildContext context, DateTime day) {
    final int daysAgo = DateUtils.dateOnly(DateTime.now()).difference(day).inDays;
    if (daysAgo == 0) return getTranslated('today', context)!;
    if (daysAgo == 1) return getTranslated('yesterday', context)!;
    return DateFormat('EEEE d MMMM', Localizations.localeOf(context).languageCode).format(day);
  }
}

class OrderShimmer extends StatelessWidget {
  const OrderShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      physics: NeverScrollableScrollPhysics(),
      child: LavkooBonesWidget(height: 76, count: 9, padding: EdgeInsets.symmetric(horizontal: 16)),
    );
  }
}
