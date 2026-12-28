import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/top_most_product_card_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';

class MostPopularProductScreen extends StatelessWidget {
  const MostPopularProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async{
        Provider.of<ProductController>(context,listen: false).getMostPopularProductList(1, context, LocalizationController.apiLanguageCode(context));
      },
      child: Consumer<ProductController>(
        builder: (context, productController, child) {
          List<Product>? productList;
          productList = productController.mostPopularProductList;
          return Column(mainAxisSize: MainAxisSize.min, children: [

            if (productList == null)
              const LavkooBonesWidget(count: 4, height: 80, padding: EdgeInsets.fromLTRB(16, 24, 16, 0)),

            productList != null ? productList.isNotEmpty ?
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: productList.length,
                itemBuilder: (context, index) {
                  return TopMostProductWidget(rank: index + 1, productModel: productList![index], isPopular: true, totalSold: productList[index].totalQtySold.toString()).animateListEntrance(index);
                },
              ),
            ) : Padding(padding: EdgeInsets.only(top: MediaQuery.of(context).size.height / 3),
              child: const NoDataScreen(title: 'no_product_found', scene: LavkooScene.shelf),
            ) : const SizedBox.shrink(),

            productController.isLoading ? Center(child: Padding(
              padding: const EdgeInsets.all(Dimensions.iconSizeExtraSmall),
              child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor)),
            )) : const SizedBox.shrink(),

          ]);
        },
      ),
    );
  }
}
