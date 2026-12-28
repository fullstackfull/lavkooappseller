import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_swipe_hint_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lazy_paginated_list_view.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/category_model.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/category_controller.dart';
import 'package:syriacosmeticsmanger/features/restock/controllers/restock_controller.dart';
import 'package:syriacosmeticsmanger/features/restock/domain/models/restock_product_model.dart';
import 'package:syriacosmeticsmanger/features/restock/widgets/restock_list_item_widget.dart';
import 'package:syriacosmeticsmanger/features/restock/widgets/search_bar_widget.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What buyers wait for to come back: a line of people before each empty niche.
class RestockListScreen extends StatefulWidget {
  const RestockListScreen({super.key});

  @override
  State<RestockListScreen> createState() => _RestockListScreenState();
}

class _RestockListScreenState extends State<RestockListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<RestockController>()
      ..getRestockBrandList()
      ..setIndex(0, null, notify: false)
      ..setSearching(false, isUpdate: false)
      ..selectDate(null, null)
      ..getRestockProductList(1);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final RestockController restock = context.watch<RestockController>();
    final RestockProductModel? requests = restock.restockProductModel;

    return Scaffold(
      appBar: CustomAppBarWidget(
          title: getTranslated('request_restock_request', context)),
      body: Column(children: <Widget>[
        SearchBarWidget(controller: _searchController),
        _Categories(restock: restock),
        Expanded(
          child: requests == null
              ? LavkooUnreadWidget(
                  why: restock.whyNotRead(),
                  again: () => restock.getRestockProductList(1),
                  waiting: const LavkooBonesWidget(
                      height: 210, count: 4, padding: EdgeInsets.all(16)),
                )
              : RefreshIndicator(
                  onRefresh: () => restock.getRestockProductList(1),
                  child: requests.data?.isEmpty ?? true
                      ? NoDataScreen(
                          title: restock.isNarrowed
                              ? 'product_not_found'
                              : 'no_restock_requests',
                          scene: restock.isNarrowed
                              ? LavkooScene.searchNone
                              : LavkooScene.bell)
                      : _lines(restock, requests),
                ),
        ),
      ]),
    );
  }

  Widget _lines(RestockController restock, RestockProductModel requests) =>
      LazyPaginatedListView(
        totalSize: requests.totalSize,
        offset: requests.offset,
        onPaginate: restock.getRestockProductList,
        padding:
            EdgeInsets.only(bottom: 24 + MediaQuery.paddingOf(context).bottom),
        header: _Head(count: requests.totalSize ?? requests.data!.length),
        itemCount: requests.data!.length,
        itemBuilder: (_, int index) => RestockListItemWidget(
          key: ValueKey<int?>(requests.data![index].id),
          request: requests.data![index],
        ).animateListEntrance(index),
      );
}

class _Categories extends StatelessWidget {
  const _Categories({required this.restock});

  final RestockController restock;

  @override
  Widget build(BuildContext context) {
    final List<CategoryModel>? all =
        context.watch<CategoryController>().categoryList;
    if (all == null) return const SizedBox.shrink();

    return LavkooChoicesWidget<int>(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      choices: <int, String>{
        0: getTranslated('all', context)!,
        for (final (int index, CategoryModel category) in all.indexed)
          index + 1: category.name ?? '',
      },
      chosen: restock.categoryIndex,
      onChosen: (int index) => restock
        ..setIndex(index, index == 0 ? null : all[index - 1].id)
        ..getRestockProductList(1),
    );
  }
}

class _Head extends StatelessWidget {
  const _Head({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LavkooSwipeHintWidget(
            list: RestockListItemWidget.list,
            words: getTranslated('swipe_a_restock_request', context)!,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: Text(Counted.products.inWords(context, count),
                style: LavkooType.title
                    .copyWith(color: LavkooPalette.of(context).text)),
          ),
        ],
      );
}
