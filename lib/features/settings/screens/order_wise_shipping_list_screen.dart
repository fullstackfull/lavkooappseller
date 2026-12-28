import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/shipping/controllers/shipping_controller.dart';

import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/settings/controllers/business_controller.dart';
import 'package:syriacosmeticsmanger/features/settings/screens/order_wise_shipping_add_screen.dart';
import 'package:syriacosmeticsmanger/features/settings/widgets/order_wise_shipping_card_widget.dart';
import 'package:syriacosmeticsmanger/features/shipping/widgets/drop_down_for_shipping_type_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class OrderWiseShippingScreen extends StatefulWidget {
  const OrderWiseShippingScreen({super.key});

  @override
  State<OrderWiseShippingScreen> createState() => OrderWiseShippingScreenState();
}

class OrderWiseShippingScreenState extends State<OrderWiseShippingScreen> {
  @override
  void initState() {
    super.initState();
    Provider.of<ShippingController>(context, listen: false).iniType('order_wise');
    Provider.of<BusinessController>(context, listen: false).getBusinessList(context);
    _load();
  }

  Future<void> _load() => Provider.of<ShippingController>(context, listen: false)
      .getShippingList(Provider.of<AuthController>(context, listen: false).getUserToken());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('business_settings', context)),
      body: Column(children: [
        const DropDownForShippingTypeWidget(),
        Expanded(
          child: Consumer<ShippingController>(builder: (context, shipProv, _) {
            final ways = shipProv.shippingList;

            if (ways == null) {
              return const SingleChildScrollView(
                physics: NeverScrollableScrollPhysics(),
                child: LavkooBonesWidget(height: 96, count: 5, padding: EdgeInsets.all(16)),
              );
            }
            if (ways.isEmpty) {
              return LavkooEmptyWidget(
                scene: LavkooScene.van,
                title: getTranslated('no_shipping_way_yet', context)!,
                note: getTranslated('no_shipping_way_yet_note', context),
              );
            }

            return RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                itemCount: ways.length,
                itemBuilder: (_, int index) =>
                    OrderWiseShippingCardWidget(shipProv: shipProv, shippingModel: ways[index], index: index)
                        .animateListEntrance(index),
              ),
            );
          }),
        ),
      ]),
      bottomNavigationBar: LavkooBottomBarWidget(children: [
        FilledButton.icon(
          onPressed: () => OrderWiseShippingAddScreen.show(context),
          icon: const Icon(Icons.add_rounded, size: 20),
          label: Text(getTranslated('add_shipping_way', context)!),
        ),
      ]),
    );
  }
}
