import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/shipping/controllers/shipping_controller.dart';

import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/shipping/widgets/drop_down_for_shipping_type_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class ProductWiseShippingWidget extends StatefulWidget {
  const ProductWiseShippingWidget({super.key});

  @override
  State<ProductWiseShippingWidget> createState() => _ProductWiseShippingWidgetState();
}

class _ProductWiseShippingWidgetState extends State<ProductWiseShippingWidget> {
  @override
  void initState() {
    Provider.of<ShippingController>(context, listen: false).iniType('product_type');
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('shipping_method', context)),
      body: Column(children: [
        const DropDownForShippingTypeWidget(),
        Expanded(
          child: LavkooEmptyWidget(
            scene: LavkooScene.shelf,
            title: getTranslated('product_wise_means', context)!,
            note: getTranslated('product_wise_delivery_note', context),
          ),
        ),
      ]),
    );
  }
}
