import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order/enums/order_step_enum.dart';
import 'package:syriacosmeticsmanger/features/order/screens/order_screen.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/order_step_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/reach_customer_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_list_filter_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/screens/order_details_screen.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_list_filter_bottomsheet_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_setup_bottom_sheet.dart';
import 'package:syriacosmeticsmanger/features/refund/controllers/refund_controller.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart'
    hide Order;
import 'package:syriacosmeticsmanger/features/refund/enums/refund_period_enum.dart';
import 'package:syriacosmeticsmanger/features/refund/screens/refund_details_screen.dart';
import 'package:syriacosmeticsmanger/features/refund/screens/refund_screen.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/change_log_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_decision_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_period_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/returns/controllers/return_controller.dart';
import 'package:syriacosmeticsmanger/features/returns/domain/models/return_models.dart';
import 'package:syriacosmeticsmanger/features/returns/screens/return_details_screen.dart';
import 'package:syriacosmeticsmanger/features/returns/widgets/return_deed_sheets.dart';

/// The pages a shop works on all day, for `tool/draw_the_app_test.dart`: orders, goods, stock and the till.
///
/// `ORDER=124029` names the order, the request for money or the return of the shop that is opened.
final int _order = int.parse(Platform.environment['ORDER'] ?? '1105');

final Map<String, Widget Function()> pagesOfTheCounter =
    <String, Widget Function()>{
  'orders-pending': () => const _OrdersAt(tab: 1),
  'orders-on-the-road': () => const _OrdersAt(tab: 8),
  'orders-delivered': () => const _OrdersAt(tab: 3),
  'orders-failed': () => const _OrdersAt(tab: 5),
  'orders-filtered': () => _OrdersAt(
      tab: 0, narrow: (OrderListFilterModel filter) => filter.onlyPosOrder = 1),
  'orders-filter-days': () => _OrdersAt(
      tab: 0,
      isFilterOpen: true,
      narrow: (OrderListFilterModel filter) => filter
        ..filterDateType = 'custom_date'
        ..onlyWebsiteOrders = 1
        ..orderStatus.addAll(<String>['pending', 'delivered'])
        ..paymentStatusPaid = 1),
  'order-details': () => OrderDetailsScreen(orderId: _order),
  'order-step': () => _withAnOrder((BuildContext context, Order order) =>
      OrderStepSheetWidget.show(context,
          order: order, step: OrderStep.after(order)!)),
  'order-reach': () => _withAnOrder(ReachCustomerSheetWidget.show),
  'order-cancel': () => _withAnOrder(CancelOrderSheetWidget.show),
  'order-setup': () => _OverAnOrder(
      open: (BuildContext context, Order order) => OrderSetupBottomSheet.show(
          context,
          order: order,
          isOnlyDigital: false)),
  'refund-details': () => RefundDetailsScreen(
      refundModel: RefundModel(id: _order), fromNotification: true),
  'refund-approve': () => _withARefund(RefundDecisionSheetWidget.approve),
  'refund-reject': () => _withARefund(RefundDecisionSheetWidget.reject),
  'refund-period': () => _Over(
      page: const RefundScreen(fromNotification: false),
      open: (BuildContext context) => showLavkooSheet<void>(context,
          (_) => const RefundPeriodSheetWidget(chosen: RefundPeriod.thisWeek))),
  'refund-log': () => _Over(
        page: const ChangeLogWidget(paidBy: 'cash_on_delivery'),
        open: (BuildContext context) async {
          final RefundController refunds = context.read<RefundController>();
          await refunds.getSingleRefundModel(context, _order);
          if (!context.mounted) return;
          await refunds.getRefundReqInfo(
              context, refunds.refundModel!.orderDetailsId);
        },
      ),
  'return-details': () => ReturnDetailsScreen(returnId: _order),
  'return-receive': () => _overAReturn(ReceiveReturnSheetWidget.show),
  'return-on-its-way': () => _overAReturn(ReturnOnItsWaySheetWidget.show),
  'return-reject': () => _overAReturn(RejectReturnSheetWidget.show),
};

/// The list of orders as it opens with one of its stops chosen.
class _OrdersAt extends StatefulWidget {
  const _OrdersAt({required this.tab, this.narrow, this.isFilterOpen = false});

  final int tab;
  final void Function(OrderListFilterModel filter)? narrow;
  final bool isFilterOpen;

  @override
  State<_OrdersAt> createState() => _OrdersAtState();
}

class _OrdersAtState extends State<_OrdersAt> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final OrderController orders = context.read<OrderController>()
        ..setIndex(context, widget.tab);
      if (widget.narrow == null) return;
      widget.narrow!(orders.filterModel);
      if (widget.isFilterOpen) {
        showLavkooSheet<void>(
            context, (_) => const OrderListFilterBottomSheet());
      } else {
        orders.getOrderList(context, 1, orders.orderType, orders.filterModel);
      }
    });
  }

  @override
  void deactivate() {
    context
        .read<OrderController>()
        .resetFilters(notify: false, refreshOrderList: false);
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) =>
      const OrderScreen(isBacButtonExist: true);
}

/// A page with something opened over it, as a hand would once the page is there.
class _Over extends StatefulWidget {
  const _Over({required this.page, required this.open});

  final Widget page;
  final Future<void> Function(BuildContext context) open;

  @override
  State<_Over> createState() => _OverState();
}

class _OverState extends State<_Over> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.open(context));
  }

  @override
  Widget build(BuildContext context) => widget.page;
}

/// A sheet about the first order of the list that waits, over that list.
Widget _withAnOrder(void Function(BuildContext context, Order order) open) =>
    _Over(
      page: const OrderScreen(isBacButtonExist: true),
      open: (BuildContext context) async {
        final OrderController orders = context.read<OrderController>();
        await orders.getOrderList(context, 1, 'pending', null);
        if (!context.mounted || orders.orderModel!.orders!.isEmpty) return;
        open(context, orders.orderModel!.orders!.first);
      },
    );

/// A sheet about the request for money that is asked for, over the list.
Widget _withARefund(
        void Function(BuildContext context, RefundModel refund) open) =>
    _Over(
      page: const RefundScreen(fromNotification: false),
      open: (BuildContext context) async {
        final RefundController refunds = context.read<RefundController>();
        await refunds.getRefundList(context);
        if (!context.mounted) return;
        open(
            context,
            refunds.refundList!
                .firstWhere((RefundModel refund) => refund.id == _order));
      },
    );

/// A sheet about the return that is asked for, over its page.
Widget _overAReturn(
        void Function(BuildContext context, ReturnShipmentModel shipment)
            open) =>
    _Over(
      page: ReturnDetailsScreen(returnId: _order),
      open: (BuildContext context) async {
        final ReturnController returns = context.read<ReturnController>();
        await returns.getReturn(_order);
        if (context.mounted) open(context, returns.current!);
      },
    );

/// A sheet over the page of the order that is asked for, once it is read.
class _OverAnOrder extends StatefulWidget {
  const _OverAnOrder({required this.open});

  final void Function(BuildContext context, Order order) open;

  @override
  State<_OverAnOrder> createState() => _OverAnOrderState();
}

class _OverAnOrderState extends State<_OverAnOrder> {
  late final OrderDetailsController _details =
      context.read<OrderDetailsController>()..addListener(_openOnce);
  bool _isOpen = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _openOnce();
  }

  void _openOnce() {
    final Order? order = _details.orderDetails?.firstOrNull?.order;
    if (_isOpen || order == null || _details.orderStatusList.isEmpty) return;
    _isOpen = true;
    WidgetsBinding.instance
        .addPostFrameCallback((_) => widget.open(context, order));
  }

  @override
  void dispose() {
    _details.removeListener(_openOnce);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => OrderDetailsScreen(orderId: _order);
}
