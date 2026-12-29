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
import 'package:syriacosmeticsmanger/features/product/domain/models/top_selling_product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/best_sellers_podium_widget.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/sold_product_row_widget.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';

/// What sells best: the first three on a podium, and behind them each with a bar as long as its part of what the first
/// one sold.
class TopSellingProductScreen extends StatefulWidget {
  const TopSellingProductScreen({super.key});

  @override
  State<TopSellingProductScreen> createState() =>
      _TopSellingProductScreenState();
}

class _TopSellingProductScreenState extends State<TopSellingProductScreen> {
  @override
  void initState() {
    super.initState();
    if (context.read<ProductController>().topSellingProductModel == null) {
      _read(1);
    }
  }

  Future<void> _read(int page) => context
      .read<ProductController>()
      .getTopSellingProductList(
          page, context, LocalizationController.apiLanguageCode(context));

  @override
  Widget build(BuildContext context) {
    final ProductController products = context.watch<ProductController>();
    final TopSellingProductModel? sold = products.topSellingProductModel;
    if (sold == null) {
      return LavkooUnreadWidget(
          why: products.whyNotRead(ProductController.bestSelling),
          again: () => _read(1),
          waiting: const LavkooBonesWidget(
              count: 5, height: 96, padding: EdgeInsets.all(16)));
    }

    final List<Product> ranked = <Product>[
      for (final Products line in sold.products ?? const <Products>[])
        if (line.product != null) line.product!,
    ];

    return RefreshIndicator(
      onRefresh: () => _read(1),
      child: ranked.isEmpty
          ? const NoDataScreen(scene: LavkooScene.shelf)
          : _ranked(sold, ranked),
    );
  }

  Widget _ranked(TopSellingProductModel sold, List<Product> ranked) {
    final int onThePodium = ranked.length >= BestSellersPodiumWidget.places
        ? BestSellersPodiumWidget.places
        : 0;

    return LazyPaginatedListView(
      totalSize: sold.totalSize,
      offset: int.tryParse(sold.offset ?? ''),
      onPaginate: _read,
      padding: EdgeInsets.only(
          top: 8, bottom: 32 + MediaQuery.paddingOf(context).bottom),
      header: onThePodium == 0
          ? null
          : BestSellersPodiumWidget(
              first: ranked.take(onThePodium).toList()),
      itemCount: ranked.length - onThePodium,
      itemBuilder: (_, int index) {
        final int place = index + onThePodium;

        return SoldProductRowWidget(
          key: ValueKey<int?>(ranked[place].id),
          product: ranked[place],
          place: place + 1,
          most: ranked.first.totalQtySold ?? 0,
        ).animateListEntrance(index);
      },
    );
  }
}
