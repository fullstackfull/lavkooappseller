import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/features/product/screens/most_popular_product_screen.dart';
import 'package:syriacosmeticsmanger/features/product/screens/top_selling_product_screen.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// The first among the products, read two ways: by what was sold of them, and by what their buyers wrote.
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key, this.isPopular = false});

  /// Whether it opens on what buyers wrote.
  final bool isPopular;

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late bool _isByReviews = widget.isPopular;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: CustomAppBarWidget(
            title: getTranslated('your_top_products', context)),
        body: Column(children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: LavkooSegmentsWidget<bool>(
              segments: <bool, String>{
                false: getTranslated('by_sales', context)!,
                true: getTranslated('by_reviews', context)!,
              },
              chosen: _isByReviews,
              onChosen: (bool isByReviews) =>
                  setState(() => _isByReviews = isByReviews),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: LavkooMotion.of(context).duration,
              child: _isByReviews
                  ? const MostPopularProductScreen()
                  : const TopSellingProductScreen(),
            ),
          ),
        ]),
      );
}
