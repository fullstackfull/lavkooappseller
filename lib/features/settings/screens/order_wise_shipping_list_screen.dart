import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_more_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/settings/controllers/business_controller.dart';
import 'package:syriacosmeticsmanger/features/settings/screens/order_wise_shipping_add_screen.dart';
import 'package:syriacosmeticsmanger/features/settings/widgets/way_of_delivery_widget.dart';
import 'package:syriacosmeticsmanger/features/shipping/controllers/shipping_controller.dart';
import 'package:syriacosmeticsmanger/features/shipping/domain/models/shipping_model.dart';
import 'package:syriacosmeticsmanger/features/shipping/domain/way_of_charging.dart';
import 'package:syriacosmeticsmanger/features/shipping/widgets/way_of_charging_stage_widget.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One price for a whole order: the ways a customer may choose from, each as the road it goes.
class OrderWiseShippingScreen extends StatefulWidget {
  const OrderWiseShippingScreen({super.key});

  @override
  State<OrderWiseShippingScreen> createState() =>
      _OrderWiseShippingScreenState();
}

class _OrderWiseShippingScreenState extends State<OrderWiseShippingScreen> {
  @override
  void initState() {
    super.initState();
    context.read<BusinessController>().getBusinessList(context);
    _load();
  }

  Future<void> _load() => context
      .read<ShippingController>()
      .getShippingList(context.read<AuthController>().getUserToken());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          children: <Widget>[
            const WayOfChargingStageWidget(way: WayOfCharging.order),
            ..._ways(context.watch<ShippingController>()),
          ],
        ),
      ),
      bottomNavigationBar: LavkooBottomBarWidget(children: <Widget>[
        FilledButton.icon(
          onPressed: () => OrderWiseShippingAddScreen.show(context),
          icon: const Icon(Icons.add_rounded, size: 20),
          label: Text(getTranslated('add_shipping_way', context)!),
        ),
      ]),
    );
  }

  List<Widget> _ways(ShippingController shipping) {
    final List<ShippingModel>? ways = shipping.shippingList;
    final String? why = shipping.whyNotRead(ShippingController.ways);

    if (ways == null) {
      return <Widget>[
        if (why != null)
          LavkooUnreadWidget(why: why, again: _load)
        else
          const LavkooBonesWidget(height: 148, count: 3),
      ];
    }
    if (ways.isEmpty) {
      return <Widget>[
        LavkooEmptyWidget(
          scene: LavkooScene.van,
          sceneSize: 120,
          title: getTranslated('no_shipping_way_yet', context)!,
          note: getTranslated('no_shipping_way_yet_note', context),
        ),
      ];
    }

    return <Widget>[
      for (final (int at, ShippingModel way) in ways.indexed)
        _Way(way: way).animateListEntrance(at),
    ];
  }
}

/// A way with whether customers find it, and what can be done about it.
class _Way extends StatelessWidget {
  const _Way({required this.way});

  final ShippingModel way;

  @override
  Widget build(BuildContext context) {
    final bool isOffered = way.status == 1;

    return LavkooPaperWidget(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsetsDirectional.fromSTEB(18, 10, 18, 8),
      child: Column(children: <Widget>[
        WayOfDeliveryWidget(
          name: way.title ?? '',
          takes: way.duration ?? '',
          price: PriceConverter.convertPrice(context, way.cost),
          isOffered: isOffered,
          trailing: Transform.translate(
            offset: Offset(
                Directionality.of(context) == TextDirection.rtl ? -12 : 12, 0),
            child: LavkooMoreWidget(actions: <LavkooAction>[
              LavkooAction(
                icon: Icons.edit_outlined,
                name: getTranslated('edit', context)!,
                onTap: () =>
                    OrderWiseShippingAddScreen.show(context, shipping: way),
              ),
              LavkooAction(
                icon: Icons.delete_outline_rounded,
                name: getTranslated('delete', context)!,
                isDanger: true,
                onTap: () => _delete(context),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 6),
        LavkooSwitchFieldWidget(
          title: getTranslated(
              isOffered ? 'offered_at_checkout' : 'not_offered_at_checkout',
              context)!,
          value: isOffered,
          onChanged: context.select((ShippingController it) => it.isLoading)
              ? null
              : (bool isOn) => _offer(context, isOn),
        ),
      ]),
    );
  }

  Future<void> _offer(BuildContext context, bool isOffered) async {
    final String? refusal = await context
        .read<ShippingController>()
        .shippingOnOff(way, isOffered: isOffered);
    if (refusal != null && context.mounted) {
      showCustomSnackBarWidget(refusal, context,
          sanckBarType: SnackBarType.error);
    }
  }

  void _delete(BuildContext context) => showLavkooSheet<bool>(
        context,
        (BuildContext context) => LavkooDeedSheetWidget(
          title: getTranslated(
              'are_you_sure_want_to_delete_this_shipping_method', context)!,
          action: getTranslated('delete', context)!,
          icon: Icons.delete_outline_rounded,
          isGrave: true,
          done: getTranslated('shipping_method_deleted_successfully', context)!,
          refused: getTranslated('shipping_way_was_not_deleted', context)!,
          about: (BuildContext context, bool isDone) => Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: WayOfDeliveryWidget(
              name: way.title ?? '',
              takes: way.duration ?? '',
              price: PriceConverter.convertPrice(context, way.cost),
              isOffered: false,
            ),
          ),
          onDeed: () =>
              context.read<ShippingController>().deleteShipping(way.id!),
          child: Text(
              getTranslated('customers_no_longer_find_this_way', context)!,
              style: LavkooType.note.copyWith(
                  height: 1.6, color: LavkooPalette.of(context).secondText)),
        ),
      );
}
