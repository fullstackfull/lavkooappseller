import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/product/screens/most_popular_product_screen.dart';
import 'package:syriacosmeticsmanger/features/product/screens/top_selling_product_screen.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The first among the products: by what was sold of them, or by what their buyers say.
class ProductListScreen extends StatelessWidget {
  const ProductListScreen(
      {super.key, required this.title, this.isPopular = false});

  final String title;
  final bool isPopular;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: CustomAppBarWidget(title: getTranslated(title, context)),
        body: isPopular
            ? const MostPopularProductScreen()
            : const TopSellingProductScreen(),
      );
}
