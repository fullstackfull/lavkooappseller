import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/category_model.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/category_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';

class CategoryFilterBottomSheetWidget extends StatelessWidget {
  const CategoryFilterBottomSheetWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Consumer2<CategoryController, ProductController>(
      builder: (context, categoryProvider, productProvider, _) {
        final List<CategoryModel>? categoryList = categoryProvider.categoryList;
        final bool isReady = categoryList != null && categoryList.isNotEmpty && categoryProvider.selectedCategory.isNotEmpty;

        return LavkooSheetWidget(
          title: getTranslated('category_wise_filter', context)!,
          actions: [
            if(productProvider.isFilterApplied) CustomButtonWidget(
              btnTxt: getTranslated('reset', context),
              backgroundColor: palette.mutedText,
              onTap: () {
                Navigator.pop(context);
                productProvider.isFilterReset(false);
                productProvider.getPosProductList(1, context, []);
                Provider.of<CategoryController>(context,listen: false).getCategoryList(context, null, LocalizationController.apiLanguageCode(context));
              },
            ),
            if(isReady) CustomButtonWidget(
              btnTxt: getTranslated('search', context),
              onTap: () {
                if(categoryProvider.selectedCategory.isNotEmpty){
                  final List<String> ids = [
                    for(int i=0; i< categoryProvider.selectedCategory.length; i++)
                      if(categoryProvider.selectedCategory[i]!) categoryList[i].id.toString(),
                  ];
                  Navigator.pop(context);
                  Provider.of<ProductController>(context, listen: false).getPosProductList(1, context, ids);
                }else{
                  showCustomSnackBarWidget(getTranslated('please_select_a_category_to_filter', context), context, isToaster: true);
                }
              },
            ),
          ],
          child: !isReady
              ? const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
              : Wrap(spacing: 8, runSpacing: 8, children: [
                  for(int index = 0; index < categoryList.length; index++) FilterChip(
                    label: Text(categoryList[index].name ?? ''),
                    selected: categoryProvider.selectedCategory[index] ?? false,
                    onSelected: (bool isSelected) => categoryProvider.setSelectedCategoryForFilter(index, isSelected),
                  ),
                ]),
        );
      }
    );
  }
}
