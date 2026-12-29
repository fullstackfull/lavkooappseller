import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_count_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lazy_paginated_list_view.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/home/controllers/shop_figures_controller.dart';
import 'package:syriacosmeticsmanger/features/home/domain/models/shop_figures_model.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/stockout_product_card_widget.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What the shop is running out of: two niches to a line, set off against each other like the shelves of a perfumer.
class StockOutProductScreen extends StatefulWidget {
  const StockOutProductScreen({super.key});

  @override
  State<StockOutProductScreen> createState() => _StockOutProductScreenState();
}

class _StockOutProductScreenState extends State<StockOutProductScreen> {
  static const int _inALine = 2;

  @override
  void initState() {
    super.initState();
    _read(1);
  }

  Future<void> _read(int page) =>
      context.read<ProductController>().getStockOutProductList(
          page, LocalizationController.apiLanguageCode(context));

  @override
  Widget build(BuildContext context) {
    final ProductController products = context.watch<ProductController>();
    final List<Product>? runningOut = products.stockOutProductList;

    return Scaffold(
      appBar: CustomAppBarWidget(
          title: getTranslated('stock_out_product', context)),
      body: runningOut == null
          ? LavkooUnreadWidget(
              why: products.whyNotRead(ProductController.runningLow),
              again: () => _read(1),
              waiting: const LavkooBonesWidget(
                  of: LavkooBones.niches,
                  count: 6,
                  height: 158,
                  padding: EdgeInsets.all(16)))
          : RefreshIndicator(
              onRefresh: () => _read(1),
              child: runningOut.isEmpty
                  ? const NoDataScreen(
                      title: 'nothing_runs_out', scene: LavkooScene.bottleFull)
                  : _niches(products, runningOut),
            ),
    );
  }

  Widget _niches(ProductController products, List<Product> runningOut) =>
      LazyPaginatedListView(
        totalSize: products.stockOutProducts!.totalSize,
        offset: products.stockOutProducts!.offset,
        onPaginate: _read,
        padding: EdgeInsets.only(
            top: 8, bottom: 32 + MediaQuery.paddingOf(context).bottom),
        header: _HowMany(count: products.stockOutProducts!.totalSize ?? 0),
        itemCount: (runningOut.length / _inALine).ceil(),
        itemBuilder: (_, int line) {
          final int first = line * _inALine;

          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 26, 16, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 14,
              children: <Widget>[
                for (int at = first; at < first + _inALine; at++)
                  Expanded(
                    child: at < runningOut.length
                        ? Padding(
                            padding: EdgeInsets.only(top: at.isOdd ? 34 : 0),
                            child: StockOutProductWidget(
                                key: ValueKey<int?>(runningOut[at].id),
                                productModel: runningOut[at]),
                          )
                        : const SizedBox.shrink(),
                  ),
              ],
            ).animateListEntrance(line),
          );
        },
      );
}

/// How many products run out, and how that stands to the rest of the shop where its figures have been read.
class _HowMany extends StatelessWidget {
  const _HowMany({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final StockFigures? stock =
        context.select<ShopFiguresController?, StockFigures?>(
            (ShopFiguresController? figures) => figures?.stock);

    return LavkooStageWidget(
      litBy: count,
      child: Builder(
        builder: (BuildContext context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 14,
              children: <Widget>[
                LavkooCountWidget(count.grouped, size: 52),
                Expanded(
                  child: Text(getTranslated('products_that_run_out', context)!,
                      style: LavkooType.label.copyWith(
                          height: 1.5,
                          color: LavkooPalette.of(context).secondText)),
                ),
              ],
            ),
            if (stock != null && stock.total > 0) ...<Widget>[
              const SizedBox(height: 18),
              LavkooLevelsWidget(parts: <LavkooLevelPart>[
                LavkooLevelPart(
                    level: LavkooLevel.plenty,
                    count: stock.plenty,
                    figure: stock.plenty.grouped,
                    name: getTranslated('stock_enough', context)!),
                LavkooLevelPart(
                    level: LavkooLevel.low,
                    count: stock.low,
                    figure: stock.low.grouped,
                    name: getTranslated('stock_nearly_gone', context)!),
                LavkooLevelPart(
                    level: LavkooLevel.gone,
                    count: stock.soldOut,
                    figure: stock.soldOut.grouped,
                    name: getTranslated('stock_gone', context)!),
              ]),
            ],
          ],
        ),
      ),
    );
  }
}
