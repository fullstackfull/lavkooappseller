import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/features/inventory/widgets/inventory_view.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/category_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product_details/controllers/product_details_controller.dart';
import 'package:syriacosmeticsmanger/features/review/controllers/product_review_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/product_details_review_widget.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/product_details_widget.dart';


class ProductDetailsScreen extends StatefulWidget{
  final Product? productModel;
  const ProductDetailsScreen({super.key, this.productModel});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> with TickerProviderStateMixin {
  TabController? _tabController;
  int _shown = 0;

  void load(BuildContext context) {
    Provider.of<ProductReviewController>(context, listen: false).getProductWiseReviewList(context, 1, widget.productModel!.id);
    Provider.of<ProductDetailsController>(context, listen: false).getProductDetails(widget.productModel!.id);
    Provider.of<CategoryController>(context,listen: false).getCategoryList(context,null, LocalizationController.apiLanguageCode(context));
  }

  @override
  void initState() {
    super.initState();
    load(context);
    _tabController = TabController(length: 3, initialIndex: 0, vsync: this);
    _tabController!.addListener(_onTab);
  }

  void _onTab() {
    if (_shown != _tabController!.index) setState(() => _shown = _tabController!.index);
  }

  @override
  void dispose() {
    _tabController!.removeListener(_onTab);
    _tabController!.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('product_details', context)),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 12),
          child: LavkooChoicesWidget<int>(
            choices: {
              0: getTranslated('the_product', context)!,
              1: getTranslated('reviews', context)!,
              2: getTranslated('stock', context)!,
            },
            chosen: _shown,
            onChosen: _tabController!.animateTo,
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => load(context),
            child: TabBarView(
              physics: const NeverScrollableScrollPhysics(),
              controller: _tabController,
              children: [
                ProductDetailsWidget(productModel: widget.productModel),
                ProductReviewWidget(productModel: widget.productModel),
                InventoryView(
                  productId: widget.productModel?.id,
                  productName: widget.productModel?.name,
                  currentStock: widget.productModel?.currentStock ?? 0,
                ),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}
