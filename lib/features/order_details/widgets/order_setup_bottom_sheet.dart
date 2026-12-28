import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_facts.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order/enums/delivery_way_enum.dart';
import 'package:syriacosmeticsmanger/features/order/enums/order_step_enum.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/delivery_man_assign_widget.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/order_status_road_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_setup_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Everything that can be set about an order in one place: where it stands, whether it is paid, and who
/// takes it to the customer.
class OrderSetupBottomSheet extends StatefulWidget {
  const OrderSetupBottomSheet(
      {super.key, required this.order, required this.isOnlyDigital});

  final Order order;
  final bool isOnlyDigital;

  static Future<void> show(BuildContext context,
          {required Order order, required bool isOnlyDigital}) =>
      showLavkooSheet<void>(
          context,
          (_) =>
              OrderSetupBottomSheet(order: order, isOnlyDigital: isOnlyDigital));

  @override
  State<OrderSetupBottomSheet> createState() => _OrderSetupBottomSheetState();
}

class _OrderSetupBottomSheetState extends State<OrderSetupBottomSheet> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  late final OrderDetailsController _details =
      context.read<OrderDetailsController>();
  late final DeliveryManController _couriers =
      context.read<DeliveryManController>();
  bool _hasAsked = false;
  bool _isUnchanged = false;

  Order get _order => widget.order;

  /// Once the platform has taken it over, only the platform moves it.
  bool get _isInTheirHands =>
      OrderStep.isDeliveredByThePlatform(_order) &&
      !const <String>{'pending', 'confirmed', 'processing'}
          .contains(_order.orderStatus);

  bool get _isDelivered => _order.orderStatus == 'delivered';

  bool get _isDeliveredByTheShop =>
      _order.shippingResponsibility == 'sellerwise_shipping' &&
      !widget.isOnlyDigital &&
      !_order.isOfTheTill;

  @override
  void initState() {
    super.initState();
    _details.initializeOrderSetupModel(order: _order);
    _couriers
      ..setDeliveryTypeIndex(DeliveryWay.of(_order).index, false)
      ..getDeliveryManList(_order);
    _couriers.deliveryManChargeTextEditingController.text =
        _feeInFigures(_order.deliverymanCharge);
    _couriers.expectedDeliveryDateTextEditingController.text =
        _order.expectedDeliveryDate ?? '';
    _couriers.thirdPartyShippingNameTextEditingController.text =
        _order.thirdPartyServiceName ?? '';
    _couriers.thirdPartyShippingTrackingIdTextEditingController.text =
        _order.thirdPartyTrackingId ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final OrderDetailsController details =
        context.watch<OrderDetailsController>();
    final LavkooPalette palette = LavkooPalette.of(context);
    final OrderSetupModel setUp = details.orderSetupModel;

    return LavkooSheetWidget(
      title: getTranslated('set_up_the_order', context)!,
      above: _isUnchanged
          ? Text(getTranslated('there_is_no_change_to_update', context)!,
              textAlign: TextAlign.center,
              style: LavkooType.note.copyWith(color: palette.warning))
          : null,
      actions: <Widget>[
        LavkooBusyButtonWidget(
          text: getTranslated('update', context)!,
          isBusy: details.isLoading,
          onPressed: _update,
        ),
      ],
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (OrderStep.isDeliveredByThePlatform(_order))
              LavkooNoticeWidget(
                icon: Icons.local_shipping_outlined,
                child: Text(getTranslated(
                    'this_order_was_placed_with_the_inhouse_shipping',
                    context)!),
              ),
            _Part(
              title: getTranslated('where_the_order_stands', context)!,
              child: OrderStatusRoadWidget(
                statuses: _statuses(details),
                now: _order.orderStatus,
                chosen: setUp.orderStatus,
                onChosen: _isInTheirHands || _isDelivered
                    ? null
                    : (String status) =>
                        _change(() => setUp.orderStatus = status),
              ),
            ),
            _Part(
              title: getTranslated('payment_status', context)!,
              child: IgnorePointer(
                ignoring: _order.isPaid,
                child: LavkooSegmentsWidget<String>(
                  segments: <String, String>{
                    for (final String status in const <String>[
                      'paid',
                      'unpaid'
                    ])
                      status: getTranslated(status, context)!,
                  },
                  chosen: setUp.paymentStatus,
                  onChosen: (String status) =>
                      _change(() => setUp.paymentStatus = status),
                ),
              ),
            ),
            if (_isDeliveredByTheShop)
              DeliveryManAssignWidget(
                  order: _order, isLocked: _isDelivered, hasAsked: _hasAsked),
          ],
        ),
      ),
    );
  }

  /// The ones the server takes for this order, and where it stands although the shop could not put it there.
  List<String> _statuses(OrderDetailsController details) {
    final String now = _order.orderStatus ?? '';
    return <String>[
      ...details.orderStatusList,
      if (now.isNotEmpty && !details.orderStatusList.contains(now)) now,
    ];
  }

  void _change(VoidCallback change) => setState(() {
        change();
        _isUnchanged = false;
      });

  Future<void> _update() async {
    setState(() => _hasAsked = true);
    if (!_isFilledIn()) return;

    final OrderSetupModel asked = _whatIsAsked();
    final bool hasChanged = _isAnotherThanNow(asked);
    setState(() => _isUnchanged = !hasChanged);
    if (!hasChanged) return;

    final bool isTaken = await _details.setUpOrder(orderSetupModel: asked);
    if (isTaken && mounted) Navigator.pop(context);
  }

  bool _isFilledIn() {
    final bool isCourierMissing = _isDeliveredByTheShop &&
        !_isDelivered &&
        _way == DeliveryWay.ownCourier &&
        (_couriers.deliveryManIndex ?? 0) == 0;
    return _form.currentState!.validate() && !isCourierMissing;
  }

  DeliveryWay get _way =>
      DeliveryWay.values[_couriers.selectedDeliveryTypeIndex];

  /// Only what belongs to the chosen way is sent: the number of a company's parcel means nothing once the
  /// shop's own courier takes it.
  OrderSetupModel _whatIsAsked() {
    final OrderSetupModel asked = _details.orderSetupModel;
    final bool isOurs = _isDeliveredByTheShop && !_isDelivered;
    final bool isOwn = isOurs && _way == DeliveryWay.ownCourier;
    final bool isCompany = isOurs && _way == DeliveryWay.company;

    return OrderSetupModel(
      orderId: asked.orderId,
      orderStatus: asked.orderStatus,
      paymentStatus: asked.paymentStatus,
      deliveryType: isOurs ? _way.sent : null,
      deliveryManId:
          isOwn ? _couriers.deliveryManIds[_couriers.deliveryManIndex!] : null,
      deliveryManCharge: isOwn
          ? _written(_couriers.deliveryManChargeTextEditingController)
          : null,
      expectedDeliveryDate: isOwn
          ? _written(_couriers.expectedDeliveryDateTextEditingController)
          : null,
      thirdPartyDeliveryServiceName: isCompany
          ? _written(_couriers.thirdPartyShippingNameTextEditingController)
          : null,
      thirdPartyDeliveryServiceTrackingId: isCompany
          ? _written(_couriers.thirdPartyShippingTrackingIdTextEditingController)
          : null,
    );
  }

  bool _isAnotherThanNow(OrderSetupModel asked) =>
      asked.orderStatus != _order.orderStatus ||
      asked.paymentStatus != _order.paymentStatus ||
      (asked.deliveryType != null &&
          asked.deliveryType != DeliveryWay.of(_order).sent) ||
      _differs(asked.deliveryManId, _order.deliveryManId) ||
      _differs(double.tryParse(asked.deliveryManCharge ?? ''),
          _order.deliverymanCharge ?? 0) ||
      _differs(asked.expectedDeliveryDate, _order.expectedDeliveryDate) ||
      _differs(
          asked.thirdPartyDeliveryServiceName, _order.thirdPartyServiceName) ||
      _differs(asked.thirdPartyDeliveryServiceTrackingId,
          _order.thirdPartyTrackingId);

  /// Something that is not asked for stays as it is.
  bool _differs(Object? asked, Object? now) => asked != null && asked != now;

  String? _written(TextEditingController field) =>
      field.text.trim().isEmpty ? null : field.text.trim();

  /// As somebody would write it, a whole amount without its empty decimals.
  String _feeInFigures(double? fee) =>
      (fee ?? 0) == 0 ? '' : fee.toString().replaceFirst(RegExp(r'\.0$'), '');
}

class _Part extends StatelessWidget {
  const _Part({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(title,
                style: LavkooType.title
                    .copyWith(color: LavkooPalette.of(context).text)),
            const SizedBox(height: 12),
            child,
          ],
        ),
      );
}
