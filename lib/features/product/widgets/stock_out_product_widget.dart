import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/product_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/screens/refund_screen.dart';
import 'package:syriacosmeticsmanger/features/product/screens/stock_out_product_screen.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/stockout_product_card_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';


class StockOutProductView extends StatelessWidget {
  final bool isHome;
  final ScrollController? scrollController;
  const StockOutProductView({super.key,  required this.isHome, this.scrollController});


  @override
  Widget build(BuildContext context) {
    final ScrollController scrollController = ScrollController();
    scrollController.addListener(() {
      if(scrollController.position.maxScrollExtent == scrollController.position.pixels &&
          Provider.of<ProductController>(context, listen: false).stockOutProductList != null
          && Provider.of<ProductController>(context, listen: false).stockOutProductList!.isNotEmpty
          && !Provider.of<ProductController>(context, listen: false).isLoading) {
        int pageSize;
        pageSize = (Provider.of<ProductController>(context, listen: false).stockOutProductPageSize!/10).ceil();

        debugPrint("===PageSize===>>$pageSize");

        if(Provider.of<ProductController>(context, listen: false).offset < pageSize) {
          Provider.of<ProductController>(context, listen: false).setOffset(Provider.of<ProductController>(context, listen: false).offset+1);

          debugPrint('end of the page');

          Provider.of<ProductController>(context, listen: false).showBottomLoader();

          Provider.of<ProductController>(context, listen: false).getStockOutProductList(
              Provider.of<ProductController>(context, listen: false).
              offset, Provider.of<LocalizationController>(context, listen: false).locale.languageCode == 'US'?
          'en':LocalizationController.apiLanguageCode(context));

        }
      }
    });


    return Consumer<ProductController>(
      builder: (context, prodProvider, child) {
        List<Product> productList;
        productList = prodProvider.stockOutProductList ?? [];


        if (isHome) {
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            LavkooSectionTitleWidget(
              title: getTranslated('stock_out_product', context)!,
              onViewAll: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StockOutProductScreen())),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (int index = 0; index < productList.length; index++)
                    ProductWidget(productModel: productList[index]).animateListEntrance(index),
                ]),
              ),
            ),
          ]);
        }

        return Column(children: [

          prodProvider.stockOutProductList != null ? productList.isNotEmpty ?
          Expanded(child: Container(
            padding: EdgeInsets.zero,
            child: ListView.builder(
              controller: scrollController,
              padding: EdgeInsets.zero,
              physics: const AlwaysScrollableScrollPhysics(),
              shrinkWrap: true,
                itemCount: productList.length,
                itemBuilder: (ctx,index){
                  return StockOutProductWidget(productModel: productList[index]).animateListEntrance(index);
                })),
          ): const Expanded(child: NoDataScreen(scene: LavkooScene.bottleFull)) : const Expanded(child: OrderShimmer()),

          prodProvider.isPaginationLoading ? Center(child: Padding(
            padding: const EdgeInsets.all(Dimensions.iconSizeExtraSmall),
            child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor)),
          )) : const SizedBox.shrink(),

        ]);
      },
    );
  }
}


