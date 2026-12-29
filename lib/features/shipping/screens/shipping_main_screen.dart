import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/features/settings/screens/order_wise_shipping_list_screen.dart';
import 'package:syriacosmeticsmanger/features/shipping/controllers/shipping_controller.dart';
import 'package:syriacosmeticsmanger/features/shipping/domain/way_of_charging.dart';
import 'package:syriacosmeticsmanger/features/shipping/screens/category_wise_shipping_screen.dart';
import 'package:syriacosmeticsmanger/features/shipping/widgets/product_wise_shipping_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// What delivery costs the customers of the shop, by each of the three ways to charge for it. It opens on
/// the way the shop charges by.
class ShippingMainScreen extends StatefulWidget {
  const ShippingMainScreen({super.key, this.way});

  /// The way it opens on instead.
  final WayOfCharging? way;

  @override
  State<ShippingMainScreen> createState() => _ShippingMainScreenState();
}

class _ShippingMainScreenState extends State<ShippingMainScreen> {
  late WayOfCharging? _shown = widget.way;

  @override
  void initState() {
    super.initState();
    context.read<ShippingController>().getSelectedShippingMethodType(context);
  }

  @override
  Widget build(BuildContext context) {
    final WayOfCharging way = _shown ??
        context.select((ShippingController shipping) => shipping.wayInUse) ??
        WayOfCharging.order;

    return Scaffold(
      appBar:
          CustomAppBarWidget(title: getTranslated('shipping_costs', context)),
      body: Column(children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
          child: LavkooSegmentsWidget<WayOfCharging>(
            segments: <WayOfCharging, String>{
              for (final WayOfCharging way in WayOfCharging.values)
                way: getTranslated(way.wire, context)!,
            },
            chosen: way,
            onChosen: (WayOfCharging chosen) => setState(() => _shown = chosen),
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: LavkooMotion.of(context).duration,
            switchInCurve: LavkooMotion.curve,
            child: KeyedSubtree(
              key: ValueKey<WayOfCharging>(way),
              child: switch (way) {
                WayOfCharging.order => const OrderWiseShippingScreen(),
                WayOfCharging.product => const ProductWiseShippingWidget(),
                WayOfCharging.category => const CategoryWiseShippingScreen(),
              },
            ),
          ),
        ),
      ]),
    );
  }
}
