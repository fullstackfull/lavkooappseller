import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/shipping/controllers/shipping_controller.dart';

import 'package:syriacosmeticsmanger/features/settings/screens/order_wise_shipping_list_screen.dart';
import 'package:syriacosmeticsmanger/features/shipping/screens/category_wise_shipping_screen.dart';
import 'package:syriacosmeticsmanger/features/shipping/widgets/product_wise_shipping_widget.dart';

class ShippingMainScreen extends StatelessWidget {
  const ShippingMainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ShippingController>(
      builder: (context, shippingProvider, _) => switch (shippingProvider.selectedShippingTypeIndex) {
        0 => const CategoryWiseShippingScreen(),
        1 => const OrderWiseShippingScreen(),
        _ => const ProductWiseShippingWidget(),
      },
    );
  }
}
