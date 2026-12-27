import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/category_controller.dart';
import 'package:syriacosmeticsmanger/features/restock/controllers/restock_controller.dart';
import 'package:syriacosmeticsmanger/features/restock/domain/models/restock_product_model.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/restock/widgets/restock_list_item_widget.dart';
import 'package:syriacosmeticsmanger/features/restock/widgets/search_bar_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';

class RestockListScreen extends StatefulWidget {
  const RestockListScreen({super.key});
  @override
  State<RestockListScreen> createState() => _RestockListScreenState();
}

class _RestockListScreenState extends State<RestockListScreen> {
  final ScrollController scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    Provider.of<RestockController>(context,listen: false).getRestockBrandList();
    Provider.of<RestockController>(context, listen: false).setIndex(0, null, notify: false);
    Provider.of<RestockController>(context, listen: false).setSearching(false, isUpdate: false);
    Provider.of<RestockController>(context, listen: false).getRestockProductList(1);

    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _emptyWhenNothingWasFound() {
    final RestockController restockController = Provider.of<RestockController>(context, listen: false);
    if (restockController.restockProductModel != null && restockController.restockProductModel?.data == []) {
      restockController.emptyReStockData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: Navigator.of(context).canPop(),
      onPopInvokedWithResult: (didPop, result) async => _emptyWhenNothingWasFound(),
      child: Scaffold(
        appBar: CustomAppBarWidget(
          title: getTranslated('request_restock_request', context),
          onBackPressed: () {
            _emptyWhenNothingWasFound();
            Navigator.pop(context);
          },
          isAction: true,
          isTooltip: true,
          widget: Consumer<RestockController>(
            builder: (context, restockController, child) =>
              (restockController.restockProductModel != null && restockController.restockProductModel!.data!.isNotEmpty)
                  ? Center(child: LavkooPillWidget(text: restockController.restockProductModel?.totalSize.toString() ?? '', color: LavkooPalette.of(context).primary))
                  : const SizedBox(),
          ),
        ),

        body: Consumer<RestockController>(
          builder: (context, restockController, child) {
            final RestockProductModel? restockProducts = restockController.restockProductModel;

            return RefreshIndicator(
              onRefresh: () async {
                Provider.of<RestockController>(context,listen: false).getRestockBrandList();
                Provider.of<RestockController>(context, listen: false).setIndex(0, null, notify: false);
                Provider.of<RestockController>(context, listen: false).setSearching(false, isUpdate: false);
                Provider.of<RestockController>(context, listen: false).getRestockProductList(1);
              },
              child: Column(children: [
                SearchBarWidget(showFilter: true, controller: _searchController),

                Consumer<CategoryController>(
                  builder: (context, categoryController, child) => categoryController.categoryList == null
                      ? const SizedBox()
                      : LavkooChoicesWidget<int>(
                          choices: {
                            0: getTranslated('all', context)!,
                            for (final (int index, category) in categoryController.categoryList!.indexed) index + 1: category.name ?? '',
                          },
                          chosen: restockController.categoryIndex,
                          onChosen: (int index) {
                            restockController.setIndex(index, index == 0 ? null : categoryController.categoryList![index - 1].id);
                            restockController.getRestockProductList(1);
                          },
                        ),
                ),
                const SizedBox(height: 12),

                Expanded(
                  child: restockProducts == null
                      ? LavkooUnreadWidget(
                          why: restockController.whyNotRead(),
                          again: () => restockController.getRestockProductList(1),
                          waiting: const LavkooBonesWidget(height: 132, count: 5, padding: EdgeInsets.symmetric(horizontal: 16)),
                        )
                      : (restockProducts.data?.isEmpty ?? true)
                      ? NoDataScreen(title: restockController.isNarrowed ? 'product_not_found' : 'no_restock_requests',
                            scene: restockController.isNarrowed ? LavkooScene.searchNone : LavkooScene.bell)
                      : SingleChildScrollView(
                          controller: scrollController,
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                          child: PaginatedListViewWidget(
                            scrollController: scrollController,
                            onPaginate: (int? offset) async => await restockController.getRestockProductList(offset!),
                            totalSize: restockProducts.totalSize,
                            offset: restockProducts.offset!,
                            itemView: ListView.builder(
                              padding: EdgeInsets.zero,
                              itemCount: restockProducts.data?.length ?? 0,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemBuilder: (context, index) => RestockListItemWidget(
                                key: ValueKey(restockProducts.data![index].id),
                                product: restockProducts.data![index].product,
                                data: restockProducts.data![index],
                                index: index,
                              ).animateListEntrance(index),
                            ),
                          ),
                        ),
                ),
              ]),
            );
          },
        ),
      ),
    );
  }
}
