import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/dashboard/screens/dashboard_screen.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/change_amount_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/due_ampunt_card.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_details_shimmer.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_payment_info_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_earning_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/shipment_hold_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_sla_countdown_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_timeline_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_setup_bottom_sheet.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/product_list_widget.dart';
import 'package:syriacosmeticsmanger/features/order_edit/controllers/order_edit_controller.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/order_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/image_diaglog_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/customer_contact_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/delivery_man_information_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/order_top_section_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/payment_status_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/shipping_and_biilling_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/third_party_delivery_info_widget.dart';
import '../../../common/basewidgets/custom_confirmation_dialog_widget.dart' show CustomConfirmationDialogWidget;
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';


class OrderDetailsScreen extends StatefulWidget {
  final int? orderId;
  final bool fromNotification;
  const OrderDetailsScreen({super.key,  required this.orderId, this.fromNotification = false});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  void _loadData(BuildContext context) async {
    if(widget.fromNotification && Provider.of<SplashController>(Get.context!, listen: false).configModel == null) {
      await Provider.of<SplashController>(Get.context!, listen: false).initConfig();
    }
    Provider.of<OrderDetailsController>(Get.context!, listen: false).getOrderDetails(widget.orderId.toString());
    // Fetched separately so a slow or failing breakdown never keeps the order
    // itself from rendering.
    Provider.of<OrderDetailsController>(Get.context!, listen: false).getOrderBreakdown(widget.orderId.toString());
    // And why a shipment of it has not left, if one has not: asked separately for the same reason, and silent when nothing is held.
    Provider.of<OrderDetailsController>(Get.context!, listen: false).getShipmentHolds(widget.orderId.toString());
  }


  bool _onlyDigital = true;

  @override
  void initState() {
    super.initState();
    // The page is told what it loads once it is drawn: a controller may not speak while it is being built.
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData(context));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: Navigator.canPop(context),
      onPopInvokedWithResult: (didPop, result) async {
        Provider.of<OrderDetailsController>(context, listen: false).emptyOrderDetails();
        if(widget.fromNotification) {
          Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (BuildContext context) => const DashboardScreen()), (route)=> false);
        } else {
          return;
        }
      },

      child: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          titleSpacing: 8,
          toolbarHeight: 64,
          title: Consumer<OrderDetailsController>(
            builder: (context, orderDetailsController,_) {
              return OrderTopSectionWidget(orderModel: orderDetailsController.orderDetails?.firstOrNull?.order, fromNotification: widget.fromNotification);
            }
          ),
        ),

        body: RefreshIndicator(
          onRefresh: () async => _loadData(context),
          child: Consumer2<OrderController, OrderDetailsController>(
            builder: (context, orderController, orderDetailsController, _) {
              if (orderDetailsController.orderDetails == null) return const OrderDetailsShimmer();
              if (orderDetailsController.orderDetails!.isEmpty) return const NoDataScreen();
              return AmountsInWidget(
                currencyCode: orderDetailsController.orderDetails!.first.order?.currencyCode,
                child: Builder(builder: (BuildContext context) => _page(context, orderDetailsController, orderController)),
              );
            },
          ),
        ),

        bottomNavigationBar: Consumer<OrderDetailsController>(builder: (_, orderDetailsController, __) {
          if(orderDetailsController.orderDetails?.isEmpty ?? true) return const SizedBox();
          return orderDetailsController.orderDetails?[0].order?.orderType == 'POS'  ? const SizedBox() : Container(
            decoration: LavkooShape.bar(context),
            padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + MediaQuery.paddingOf(context).bottom),
            child: CustomButtonWidget(
              backgroundColor: (orderDetailsController.orderDetails == null ) ? Theme.of(context).hintColor : Theme.of(context).primaryColor,
              btnTxt: getTranslated('order_setup', context),
              onTap: (orderDetailsController.orderDetails == null ) ? null : () {

                showModalBottomSheet(
                  backgroundColor: Theme.of(context).cardColor,
                  useSafeArea: true,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  isScrollControlled: true,
                  context: context,
                  builder: (BuildContext context){
                    return OrderSetupBottomSheet(
                      orderModel: orderDetailsController.orderDetails?[0].order,
                      onlyDigital: _onlyDigital,
                      bottomContext: context,
                    );
                  },
                );
              },
            ),
          );
        }),
      ),
    );
  }


  /// What the order comes to, in the parts the bill is read by.
  _Bill _billOf(List<OrderDetailsModel> lines) {
    final Order order = lines.first.order!;
    final bool isPos = order.orderType == 'POS';
    double itemsPrice = 0;
    double discount = 0;

    for (final OrderDetailsModel line in lines) {
      if (line.productDetails?.productType == 'physical') _onlyDigital = false;
      itemsPrice += line.price! * line.qty!;
      discount += line.discount!;
    }

    final double coupon = order.discountAmount!;

    return _Bill(
      itemsPrice: itemsPrice,
      discount: discount,
      tax: order.totalTaxAmount ?? 0,
      coupon: coupon,
      shipping: order.shippingCost!,
      isFreeShipping: order.isShippingFree ?? false,
      extraDiscount: !isPos
          ? 0
          : order.extraDiscountType == 'percent'
              ? (itemsPrice - coupon - discount) * (order.extraDiscount! / 100)
              : order.extraDiscount!,
      referral: isPos ? 0 : order.referAndEarnDiscount ?? 0,
    );
  }

  Widget _page(BuildContext context, OrderDetailsController controller,
      OrderController orderController) {
    final List<OrderDetailsModel> lines = controller.orderDetails!;
    final OrderDetailsModel first = lines.first;
    final Order order = first.order!;
    final bool isPos = order.orderType == 'POS';
    final _Bill bill = _billOf(lines);
    final double due = first.latestEditHistory?.orderDueAmount ?? 0;
    final double toReturn = first.latestEditHistory?.orderReturnAmount ?? 0;
    final bool isEdited = order.editedStatus == 1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: <Widget>[
        OrderPaymentInfoWidget(total: bill.total).animateSectionEntrance(index: 0),
        const SizedBox(height: 16),

        // What waits for the seller comes before what there is to read: a deadline is only useful before
        // it passes, and a held shipment is the reason the order was opened. Each draws nothing when
        // there is nothing to say.
        const OrderSlaCountdownWidget(),
        const ShipmentHoldWidget(),
        if (isEdited && due > 0 && first.latestEditHistory!.orderDuePaymentMethod != 'cash_on_delivery')
          AmountDueCard(
            showButton: true,
            title: getTranslated('amount_due', context)!,
            price: PriceConverter.convertPrice(context, due),
            description: getTranslated('after_editing_the_order_amount_has_increased', context)!,
            buttonText: getTranslated('switch_to_cod', context)!,
            onTap: () {
                                showAnimatedDialogWidget( context,
                                  Consumer<OrderEditController>(
                                    builder: (context, orderEditController, child) {
                                    return CustomConfirmationDialogWidget(
                                      icon: Images.switchToCodIcon,
                                      title: getTranslated('switch_to_cash_on_delivery', context) ?? '',
                                      description: getTranslated('before_switching_this_order_to_cash_on_delivery', context) ?? '',
                                      highlightTexts: [getTranslated('cash_on_delivery_cod', context) ?? ''],
                                      isLoading: orderEditController.isLoading,
                                      onYesPressed: () {
                                        orderEditController.switchToCod(order.id!).then((response) {
                                          if(response.response?.statusCode == 200) {
                                            Navigator.of(Get.context!).pop();
                                          }
                                        });
                                      },
                                    );
                                  })
                                );
            },
          ),
        if (isEdited && toReturn > 0 && first.latestEditHistory!.orderReturnPaymentStatus != 'returned')
          AmountDueCard(
            showButton: false,
            title: getTranslated('need_to_return', context)!,
            price: PriceConverter.convertPrice(context, toReturn),
            description: getTranslated('the_order_amount_was_reduced_after_editing', context)!,
            buttonText: '',
            onTap: null,
          ),
        ProductListWidget(orderId: widget.orderId ?? 0).animateSectionEntrance(index: 1),
        CustomerContactWidget(orderModel: order).animateSectionEntrance(index: 2),
        if (!isPos)
          ShippingAndBillingWidget(orderModel: order, onlyDigital: _onlyDigital, orderType: order.orderType!)
              .animateSectionEntrance(index: 3),
        if (order.deliveryMan != null)
          DeliveryManContactInformationWidget(orderModel: order, orderType: order.orderType, onlyDigital: _onlyDigital)
              .animateSectionEntrance(index: 4),
        if (order.thirdPartyServiceName != null)
          ThirdPartyDeliveryInfoWidget(orderModel: order).animateSectionEntrance(index: 4),
        ChangeAmountWidget(
          amount: order.bringCashAmount ?? 0,
          currency: order.bringChangeAmountCurrency ?? '',
        ),
        if (order.orderNote?.trim().isNotEmpty ?? false)
          LavkooNoticeWidget(
            icon: Icons.sticky_note_2_outlined,
            color: LavkooPalette.of(context).primary,
            title: getTranslated('order_note', context)!,
            child: Text(order.orderNote!),
          ),
        _billOnPaper(context, order, bill).animateSectionEntrance(index: 5),
        PaymentStatusWidget(order: orderController, orderModel: order, orderDetailsModel: first)
            .animateSectionEntrance(index: 6),

        // What the order is worth to the seller: the total above is the customer's number, not theirs.
        const OrderEarningWidget(),
        const OrderTimelineWidget(),
        if (first.orderEditHistory?.isNotEmpty ?? false) _editLog(context, first),
        if (first.verificationImages?.isNotEmpty ?? false) _pictures(context, first),
      ],
    );
  }

  Widget _billOnPaper(BuildContext context, Order order, _Bill bill) {
    final bool isPos = order.orderType == 'POS';
    String money(double? amount) => PriceConverter.convertPrice(context, amount);
    Widget line(String name, String value) =>
        LavkooFactWidget(name: getTranslated(name, context)!, value: value);

    return LavkooGroupWidget(
      title: getTranslated('billing_summery', context)!,
      child: Column(children: <Widget>[
        if (order.editedStatus == 1)
          LavkooNoticeWidget(
            icon: Icons.info_outline_rounded,
            child: Text(getTranslated('total_bill_has_been_updated_after', context) ?? ''),
          ),
        line('sub_total', money(bill.itemsPrice)),
        line('tax', '+ ${money(bill.tax)}'),
        line('discount', '- ${money(bill.discount)}'),
        if (bill.referral > 0) line('referral_discount', '- ${money(bill.referral)}'),
        if (isPos) line('extra_discount', '- ${money(bill.extraDiscount)}'),
        line('coupon_discount', '- ${money(bill.coupon)}'),
        if (!_onlyDigital)
          LavkooFactWidget(
            name: getTranslated('shipping_fee', context)! + _shippingFreeText(order),
            value: '${bill.isFreeShipping ? '' : '+ '}${money(bill.shipping)}',
          ),
        const Divider(height: 20),
        LavkooFactWidget(
          name: getTranslated('total_amount', context)!,
          value: money(bill.total),
          isStrong: true,
        ),
        if (isPos) ...<Widget>[
          line('paid_amount', money(order.paidAmount)),
          line('change_amount', money(order.paidAmount! - bill.total)),
        ],
      ]),
    );
  }

  Widget _editLog(BuildContext context, OrderDetailsModel first) {
    return LavkooGroupWidget(
      title: getTranslated('edit_log', context)!,
      child: Column(children: <Widget>[
        for (int index = 0; index < first.orderEditHistory!.length; index++) ...<Widget>[
          if (index > 0) const Divider(height: 16),
          LavkooFactWidget(
            name: getTranslated('edit_by', context)!,
            value: '${first.orderEditHistory![index].editBy} (${first.orderEditHistory![index].editedUserName})',
          ),
          LavkooFactWidget(
            name: getTranslated('date', context)!,
            value: DateConverter.formatDateWithCommaAnd24Hour(DateTime.parse(first.orderEditHistory![index].createdAt!)),
          ),
        ],
      ]),
    );
  }

  Widget _pictures(BuildContext context, OrderDetailsModel first) {
    return LavkooGroupWidget(
      title: getTranslated('completed_service_picture', context) ?? '',
      child: SizedBox(
        height: 120,
        child: ListView.separated(
          itemCount: first.verificationImages!.length,
          scrollDirection: Axis.horizontal,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (BuildContext context, int index) {
            final String image = '${first.verificationImages![index].imageFullUrl?.path}';
            return InkWell(
              onTap: () => showDialog<void>(
                  context: context, builder: (_) => ImageDialogWidget(imageUrl: image)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(LavkooShape.inner),
                child: CustomImageWidget(image: image, width: 200, height: 120),
              ),
            );
          },
        ),
      ),
    );
  }

  String _shippingFreeText(Order? order) {
    if((order?.isShippingFree ?? false) && order?.shippingResponsibility == 'inhouse_shipping') {
      return ' (${getTranslated('expense_bearer_admin', context)})';
    } else if ((order?.isShippingFree ?? false) && order?.shippingResponsibility == 'sellerwise_shipping' ) {
      return ' (${getTranslated('expense_bearer_vendor', context)})';
    }
    return '';
  }

}

/// The parts of an order's bill, and what they come to.
class _Bill {
  const _Bill({
    required this.itemsPrice,
    required this.discount,
    required this.tax,
    required this.coupon,
    required this.shipping,
    required this.isFreeShipping,
    required this.extraDiscount,
    required this.referral,
  });

  final double itemsPrice;
  final double discount;
  final double tax;
  final double coupon;
  final double shipping;
  final bool isFreeShipping;
  final double extraDiscount;
  final double referral;

  double get total =>
      itemsPrice +
      tax -
      discount +
      (isFreeShipping ? 0 : shipping) -
      coupon -
      extraDiscount -
      referral;
}
