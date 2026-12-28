import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lazy_paginated_list_view.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/rated_product_widget.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';

/// What buyers wrote about most: a wall of pictures, each with its mark in the corner.
class MostPopularProductScreen extends StatefulWidget {
  const MostPopularProductScreen({super.key});

  @override
  State<MostPopularProductScreen> createState() =>
      _MostPopularProductScreenState();
}

class _MostPopularProductScreenState extends State<MostPopularProductScreen> {
  static const int _inALine = 2;

  @override
  void initState() {
    super.initState();
    if (context.read<ProductController>().mostPopularProducts == null) {
      _read(1);
    }
  }

  Future<void> _read(int page) => context
      .read<ProductController>()
      .getMostPopularProductList(
          page, context, LocalizationController.apiLanguageCode(context));

  @override
  Widget build(BuildContext context) {
    final ProductController products = context.watch<ProductController>();
    final List<Product>? rated = products.mostPopularProductList;
    if (rated == null) {
      return LavkooUnreadWidget(
          why: products.whyNotRead(ProductController.bestRated),
          again: () => _read(1),
          waiting: const LavkooBonesWidget(
              of: LavkooBones.niches,
              count: 6,
              height: 180,
              padding: EdgeInsets.all(16)));
    }

    return RefreshIndicator(
      onRefresh: () => _read(1),
      child: rated.isEmpty
          ? const NoDataScreen(
              title: 'no_product_found', scene: LavkooScene.star)
          : _wall(products.mostPopularProducts!, rated),
    );
  }

  Widget _wall(ProductModel page, List<Product> rated) => LazyPaginatedListView(
        totalSize: page.totalSize,
        offset: page.offset,
        onPaginate: _read,
        padding: EdgeInsets.fromLTRB(
            16, 8, 16, 32 + MediaQuery.paddingOf(context).bottom),
        header: RatedProductWidget(product: rated.first, isFirst: true),
        itemCount: ((rated.length - 1) / _inALine).ceil(),
        itemBuilder: (_, int line) {
          final int first = 1 + line * _inALine;

          return Padding(
            padding: const EdgeInsets.only(top: 26),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 14,
              children: <Widget>[
                for (int at = first; at < first + _inALine; at++)
                  Expanded(
                    child: at < rated.length
                        ? RatedProductWidget(
                            key: ValueKey<int?>(rated[at].id),
                            product: rated[at])
                        : const SizedBox.shrink(),
                  ),
              ],
            ).animateListEntrance(line),
          );
        },
      );
}
