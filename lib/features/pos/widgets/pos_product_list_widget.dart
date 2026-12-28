import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lazy_paginated_list_view.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/pos_product_card_widget.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/number_of.dart';

/// The goods of the counter, as many side by side as there is room for.
class PosProductListWidget extends StatelessWidget {
  const PosProductListWidget({super.key, required this.goods, this.padding});

  final ProductModel goods;
  final EdgeInsetsGeometry? padding;

  static const double _gap = 12;
  static const double _widest = 200;

  @override
  Widget build(BuildContext context) {
    final List<Product> products = goods.products ?? const <Product>[];

    return LayoutBuilder(builder: (BuildContext context, BoxConstraints room) {
      final int abreast = math.max(2, (room.maxWidth / _widest).ceil());

      return LazyPaginatedListView(
        padding: padding,
        totalSize: goods.totalSize,
        offset: intOf(goods.offset),
        onPaginate: (int page) {
          final ProductController controller =
              Provider.of<ProductController>(context, listen: false);
          return controller.getPosProductList(
              page, context, controller.posSelectedCategoryIds,
              reload: false);
        },
        itemCount: (products.length / abreast).ceil(),
        itemBuilder: (BuildContext context, int row) => Padding(
          padding: const EdgeInsets.only(bottom: 22),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: _gap,
            children: <Widget>[
              for (int place = 0; place < abreast; place++)
                Expanded(
                  child: row * abreast + place < products.length
                      ? POSProductWidget(
                          productModel: products[row * abreast + place])
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ),
      );
    });
  }
}
