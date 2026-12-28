import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/shipping/controllers/shipping_controller.dart';

import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/shipping/widgets/category_wise_shipping_card_widget.dart';
import 'package:syriacosmeticsmanger/features/shipping/widgets/drop_down_for_shipping_type_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class CategoryWiseShippingScreen extends StatefulWidget {
  const CategoryWiseShippingScreen({super.key});

  @override
  State<CategoryWiseShippingScreen> createState() => _CategoryWiseShippingScreenState();
}

class _CategoryWiseShippingScreenState extends State<CategoryWiseShippingScreen> {
  @override
  void initState() {
    super.initState();
    final ShippingController shipProv = Provider.of<ShippingController>(context, listen: false);
    final bool isKnown = shipProv.categoryWiseShipping != null;

    if (isKnown) shipProv.setShippingCost();
    shipProv.iniType('category_wise');
    shipProv.getCategoryWiseShippingMethod().then((_) {
      if (mounted && !isKnown && shipProv.categoryWiseShipping != null) setState(shipProv.setShippingCost);
    });
  }

  void _save(ShippingController shipProv) {
    final List<double> costing = <double>[
      for (final TextEditingController cost in shipProv.shippingCostController)
        double.parse(cost.text.trim().toString()),
    ];

    shipProv.setCategoryWiseShippingCost(context, shipProv.ids, costing, shipProv.isMultiplyInt).then((value) {
      if (value.response?.statusCode == 200) shipProv.getCategoryWiseShippingMethod();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ShippingController>(builder: (context, shipProv, _) {
      final categories = shipProv.categoryWiseShipping;
      final bool isReady = categories != null && shipProv.shippingCostController.length >= categories.length;

      return Scaffold(
        appBar: CustomAppBarWidget(title: getTranslated('shipping_method', context)),
        body: Column(children: [
          const DropDownForShippingTypeWidget(),
          Expanded(
            child: !isReady
                ? const SingleChildScrollView(
                    physics: NeverScrollableScrollPhysics(),
                    child: LavkooBonesWidget(height: 128, count: 4, padding: EdgeInsets.all(16)),
                  )
                : categories.isEmpty
                    ? LavkooEmptyWidget(
                        scene: LavkooScene.shelf,
                        title: getTranslated('no_category_to_ship_yet', context)!,
                        note: getTranslated('no_category_to_ship_yet_note', context),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                        itemCount: categories.length,
                        itemBuilder: (_, int index) => CategoryWiseShippingCardWidget(
                          shipProv: shipProv,
                          index: index,
                          category: categories[index].category,
                        ).animateListEntrance(index),
                      ),
          ),
        ]),
        bottomNavigationBar: !isReady || categories.isEmpty
            ? null
            : LavkooBottomBarWidget(children: [
                CustomButtonWidget(
                  btnTxt: getTranslated('save_update', context),
                  isLoading: shipProv.isLoading,
                  onTap: () => _save(shipProv),
                ),
              ]),
      );
    });
  }
}
