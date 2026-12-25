import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/shipping/controllers/shipping_controller.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The three ways to charge for delivery, each a page of its own.
class DropDownForShippingTypeWidget extends StatelessWidget {
  const DropDownForShippingTypeWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Consumer<ShippingController>(
        builder: (context, shippingProvider, _) => LavkooChoicesWidget<String>(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          choices: <String, String>{
            for (final String value in shippingProvider.shippingType)
              value: getTranslated(value == 'product_type' ? 'product_wise' : value, context)!,
          },
          chosen: shippingProvider.selectedShippingTypeName,
          onChosen: (String value) {
            if (value == shippingProvider.selectedShippingTypeName) return;
            shippingProvider.setShippingTypeIndex(
                context, value == 'category_wise' ? 0 : value == 'order_wise' ? 1 : 2);
          },
        ),
      ),
    );
  }
}
