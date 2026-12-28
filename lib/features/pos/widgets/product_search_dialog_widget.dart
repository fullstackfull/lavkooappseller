import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/searched_product_item_widget.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What the search found at the counter, in the place of the goods. While the next word is looked for, the former goods
/// stay where they are.
class ProductSearchDialogWidget extends StatelessWidget {
  const ProductSearchDialogWidget(
      {super.key, required this.again, this.padding});

  final VoidCallback again;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final ProductController goods = context.watch<ProductController>();
    final List<Product> found = goods.posProductList;

    if (goods.whyNotRead(ProductController.foundGoods) case final String why) {
      return LavkooUnreadWidget(why: why, again: again);
    }
    if (found.isEmpty) {
      return goods.isSearchingGoods
          ? const LavkooBonesWidget(
              of: LavkooBones.row, padding: EdgeInsets.only(top: 6))
          : LavkooEmptyWidget(
              scene: LavkooScene.searchNone,
              sceneSize: 120,
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 24),
              title: getTranslated('no_product_found', context)!,
              note: getTranslated('try_another_word_or_scan', context));
    }

    return ListView.separated(
      padding: padding,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: found.length,
      separatorBuilder: (BuildContext context, _) =>
          Divider(height: 1, color: LavkooPalette.of(context).border),
      itemBuilder: (_, int index) =>
          SearchedProductItemWidget(product: found[index]),
    );
  }
}
