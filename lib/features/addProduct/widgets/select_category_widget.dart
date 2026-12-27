import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_select_widget.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/category_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Where a product belongs: its category, and the ones under it as soon as there are any.
class SelectCategoryWidget extends StatelessWidget {
  const SelectCategoryWidget({super.key, required this.product});

  final Product? product;

  @override
  Widget build(BuildContext context) {
    return Consumer<CategoryController>(
      builder: (BuildContext context, CategoryController categories, _) {
        if (categories.categoryList == null) {
          return const LavkooBonesWidget(
              height: 48, padding: EdgeInsets.only(bottom: 14));
        }
        if (categories.categoryList!.isEmpty) {
          return const NoDataScreen(title: 'no_category_found', scene: LavkooScene.shelf, padding: EdgeInsets.zero);
        }

        return Column(children: <Widget>[
          _field(
            context,
            label: getTranslated('category', context)!,
            isRequired: true,
            placeholder: getTranslated('select_category', context)!,
            ids: categories.categoryIds,
            nameAt: (int place) => categories.categoryList![place].name!,
            chosen: categories.categoryIds.isEmpty ||
                    categories.categoryIndex == -1
                ? 0
                : categories.categoryIndex,
            onChosen: (int place) {
              categories.setCategoryIndex(place, true);
              categories.getSubCategoryList(
                  context,
                  place != 0 ? categories.categorySelectedIndex : 0,
                  true,
                  product);
            },
          ),
          if (categories.subCategoryList?.isNotEmpty ?? false)
            _field(
              context,
              label: getTranslated('sub_category', context)!,
              ids: categories.subCategoryIds,
              nameAt: (int place) => categories.subCategoryList![place].name!,
              chosen: categories.subCategoryIndex == -1
                  ? 0
                  : categories.subCategoryIndex,
              onChosen: (int place) {
                categories.setSubCategoryIndex(place, true);
                categories.getSubSubCategoryList(
                    place != 0 ? categories.subCategorySelectedIndex : 0, true);
              },
            ),
          if (categories.subSubCategoryList?.isNotEmpty ?? false)
            _field(
              context,
              label: getTranslated('sub_sub_category', context)!,
              ids: categories.subSubCategoryIds,
              nameAt: (int place) =>
                  categories.subSubCategoryList![place].name!,
              chosen: categories.subSubCategoryIndex == -1
                  ? 0
                  : categories.subSubCategoryIndex,
              onChosen: (int place) =>
                  categories.setSubSubCategoryIndex(place, true),
            ),
        ]);
      },
    );
  }

  /// The first of [ids] is 0, for nothing chosen yet; the names of the others start one place earlier.
  Widget _field(
    BuildContext context, {
    required String label,
    required List<int?> ids,
    required String Function(int place) nameAt,
    required int? chosen,
    required ValueChanged<int> onChosen,
    String? placeholder,
    bool isRequired = false,
  }) {
    final String nothing =
        placeholder ?? getTranslated('without_choice', context)!;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: LavkooSelectWidget<int>(
        label: label,
        isRequired: isRequired,
        placeholder: nothing,
        options: <int, String>{
          for (int place = 0; place < ids.length; place++)
            place: place == 0 ? nothing : nameAt(place - 1),
        },
        chosen: chosen,
        onChosen: onChosen,
      ),
    );
  }
}
