import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/category_model.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/pos_cart_bar_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/category_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_delegate_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/category_filter_botto_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/pos_product_list_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/pos_product_shimmer_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/product_search_dialog_widget.dart';

class POSProductScreen extends StatefulWidget {
  const POSProductScreen({super.key});

  @override
  State<POSProductScreen> createState() => _POSProductScreenState();
}

class _POSProductScreenState extends State<POSProductScreen> {
  @override
  void initState() {
    Provider.of<CategoryController>(context,listen: false).emptyCategoryList();
    Provider.of<ProductController>(context, listen: false).shoHideDialog(false,notify: false);
    Provider.of<ProductController>(context, listen: false).getPosProductList(1, context,[]);
    Provider.of<CategoryController>(context,listen: false).getCategoryList(context,null, LocalizationController.apiLanguageCode(context));
    super.initState();
  }
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('product_list', context), isCart: true, isAction: true, isBackButtonExist: false),
      body: Stack(children: [
        RefreshIndicator(
          onRefresh: () async{
            Provider.of<ProductController>(context, listen: false).getPosProductList(
              1, context, Provider.of<ProductController>(context, listen: false).posSelectedCategoryIds);
          },
          child: CustomScrollView(
            controller: _scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: SliverDelegateWidget(
                  height: 124,
                  child: ColoredBox(
                    color: LavkooPalette.of(context).background,
                    child: Column(children: [
                      Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 8), child: _search(context)),
                      Align(alignment: AlignmentDirectional.centerStart, child: _categories(context)),
                    ]),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Consumer<ProductController>(
                  builder: (context, prodProvider, child) {
                    if(prodProvider.showDialog) return const ProductSearchDialogWidget();

                    final List<Product>? productList = prodProvider.posProductModel?.products;

                    return Column(children: [
                      productList != null ? productList.isNotEmpty ?
                      PosProductListWidget(productList : productList, scrollController: _scrollController,productProvider: prodProvider) : Padding(
                        padding: EdgeInsets.symmetric(vertical: MediaQuery.of(context).size.height/8),
                        child: const NoDataScreen(scene: LavkooScene.shelf),
                      ) : const PosProductShimmerWidget(),

                      if(prodProvider.isLoading && productList != null) const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    ]);
                  }
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: Dimensions.floatingNavClearance + 72)),
            ],
          ),
        ),
        const PosCartBarWidget(),
      ]),
    );
  }

  Widget _search(BuildContext context) {
    return Consumer<ProductController>(
      builder: (context, searchProductController, _) => CustomSearchFieldWidget(
        controller: _searchController,
        hint: getTranslated('search_by_product_name', context),
        prefix: Images.iconsSearch,
        iconPressed: () => FocusScope.of(context).unfocus(),
        onChanged: (value){
          if(value.toString().isNotEmpty){
            searchProductController.getSearchedPosProductList(
              context, value, searchProductController.posSelectedCategoryIds);
          }else{
            searchProductController.shoHideDialog(false);
          }
        },
        isFilter: true,
        filterAction: () => showLavkooSheet(context, (_) => const CategoryFilterBottomSheetWidget()),
      ),
    );
  }

  /// The categories, one tap away. Several at once are chosen in the sheet of the filter.
  Widget _categories(BuildContext context) {
    return Consumer2<CategoryController, ProductController>(
      builder: (context, categoryController, productController, _) {
        final List<CategoryModel> categories = categoryController.categoryList ?? <CategoryModel>[];
        final List<String> chosen = productController.posSelectedCategoryIds;

        return LavkooChoicesWidget<String>(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          choices: <String, String>{
            '': getTranslated('all', context) ?? '',
            for(final CategoryModel category in categories) '${category.id}': category.name ?? '',
          },
          chosen: chosen.isEmpty ? '' : (chosen.length == 1 ? chosen.first : null),
          onChosen: (String id) {
            if(categoryController.selectedCategory.length == categories.length) {
              for(int index = 0; index < categories.length; index++) {
                categoryController.setSelectedCategoryForFilter(index, '${categories[index].id}' == id);
              }
            }
            productController.getPosProductList(1, context, <String>[if(id.isNotEmpty) id]);
          },
        );
      },
    );
  }
}
