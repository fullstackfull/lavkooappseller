import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bubble_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_facts.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/order_step_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_bill.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/courier_card_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_details_shimmer.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_earning_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_foot_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_goods_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_parcels_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_payment_info_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_receipt_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_timeline_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/parcel_label_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/payment_status_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/proofs_of_delivery_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/settlement_ticket_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/shipment_hold_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/helper/leave_page.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// One order from its first moment to its last: how far it has come, what is in it, where it goes, what
/// it costs, what the shop gets of it, and what has happened to it.
class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen(
      {super.key, required this.orderId, this.fromNotification = false});

  final int? orderId;
  final bool fromNotification;

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  /// How far the page is moved when the large number on it is out of sight.
  static const double _pastTheNumber = 92;

  final ScrollController _page = ScrollController();
  final ValueNotifier<bool> _isNumberOutOfSight = ValueNotifier<bool>(false);
  late final OrderDetailsController _details =
      context.read<OrderDetailsController>();
  bool _isInFront = true;

  @override
  void initState() {
    super.initState();
    _page.addListener(() =>
        _isNumberOutOfSight.value = _page.offset > _pastTheNumber);
    // The page is told what it loads once it is drawn: a controller may not speak while it is being built.
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool isInFront = ModalRoute.isCurrentOf(context) ?? true;
    final bool hasComeBack = isInFront && !_isInFront;
    _isInFront = isInFront;
    if (!hasComeBack) return;
    // Another order was opened over this one, and all of them are held in one place.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_isHere) _load();
    });
  }

  @override
  void dispose() {
    if (_details.isAbout(widget.orderId)) _details.emptyOrderDetails();
    _page.dispose();
    _isNumberOutOfSight.dispose();
    super.dispose();
  }

  bool get _isHere =>
      _details.orderDetails != null && _details.isAbout(widget.orderId);

  Future<void> _load({bool isAgain = false}) async {
    final SplashController splash = context.read<SplashController>();
    if (widget.fromNotification && splash.configModel == null) {
      await splash.initConfig();
    }
    final String order = '${widget.orderId}';
    await Future.wait(<Future<void>>[
      isAgain
          ? _details.readOrderAgain(order)
          : _details.getOrderDetails(order),
      // Fetched separately so a slow or failing breakdown never keeps the order itself from rendering.
      _details.getOrderBreakdown(order),
      // And why a shipment of it has not left, if one has not: silent when nothing is held.
      _details.getShipmentHolds(order),
      _details.getParcels(order),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final OrderDetailsController details =
        context.watch<OrderDetailsController>();
    final List<OrderDetailsModel>? lines =
        details.isAbout(widget.orderId) ? details.orderDetails : null;
    final bool isRead = lines?.isNotEmpty ?? false;

    return PopScope(
      canPop: Navigator.canPop(context),
      onPopInvokedWithResult: (bool didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: OrderBarWidget(
          lines: isRead ? lines : null,
          isNumberOutOfSight: _isNumberOutOfSight,
          onLeave: _leave,
        ),
        body: RefreshIndicator(
          onRefresh: () => _load(isAgain: isRead),
          child: lines == null
              ? LavkooUnreadWidget(
                  why: details.whyNotRead(),
                  again: _load,
                  waiting: const OrderDetailsShimmer(),
                )
              : isRead
                  ? AmountsInWidget(
                      currencyCode: lines.first.order?.currencyCode,
                      child: _Page(lines: lines, scroll: _page),
                    )
                  : Center(
                      child: LavkooEmptyWidget(
                        scene: LavkooScene.searchNone,
                        title: getTranslated('order_was_not_found', context)!,
                      ),
                    ),
        ),
        bottomNavigationBar: isRead
            ? OrderFootWidget(
                order: lines!.first.order!,
                isOnlyDigital: OrderBill.of(lines).isOnlyDigital,
              )
            : null,
      ),
    );
  }

  void _leave() => leavePage(context, home: const DashboardScreen());
}

class _Page extends StatelessWidget {
  const _Page({required this.lines, required this.scroll});

  final List<OrderDetailsModel> lines;
  final ScrollController scroll;

  /// Nobody cancels a parcel that has arrived, or one that is on its way back already.
  static const Set<String> _canBeCancelled = <String>{
    'pending',
    'confirmed',
    'processing',
  };

  @override
  Widget build(BuildContext context) {
    final OrderDetailsModel first = lines.first;
    final Order order = first.order!;
    final OrderBill bill = OrderBill.of(lines);
    final String note = order.orderNote?.trim() ?? '';

    return ListView(
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: <Widget>[
        OrderPaymentInfoWidget(total: bill.total)
            .animateSectionEntrance(index: 0),
        const SizedBox(height: 14),

        // What waits for the seller comes before what there is to read. Each draws nothing when there is
        // nothing to say.
        const ShipmentHoldWidget(),
        SettlementTicketWidget(line: first),
        if (note.isNotEmpty) _Note(note: note),
        OrderGoodsWidget(lines: lines).animateSectionEntrance(index: 1),
        if (!order.isOfTheTill)
          ParcelLabelWidget(order: order, isOnlyDigital: bill.isOnlyDigital)
              .animateSectionEntrance(index: 2),
        CourierCardWidget(order: order).animateSectionEntrance(index: 3),
        const OrderParcelsWidget(),
        OrderReceiptWidget(order: order, bill: bill),
        PaymentStatusWidget(line: first),

        // What the order is worth to the seller: the total above is the customer's number, not theirs.
        const OrderEarningWidget(),
        OrderTimelineWidget(edits: first.orderEditHistory),
        ProofsOfDeliveryWidget(
            images: first.verificationImages ?? const <VerificationImages>[]),
        if (!order.isOfTheTill && _canBeCancelled.contains(order.orderStatus))
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: LavkooGraveButtonWidget(
              text: getTranslated('cancel_the_order', context)!,
              onPressed: () => CancelOrderSheetWidget.show(context, order),
            ),
          ),
      ],
    );
  }
}

/// What the customer asked for, in their own words.
class _Note extends StatelessWidget {
  const _Note({required this.note});

  final String note;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: LavkooBubbleWidget(
          isMine: false,
          when: getTranslated('order_note', context),
          child: Text(note),
        ),
      );
}
