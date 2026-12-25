import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/searched_product_item_widget.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// What the search found, in the place of the shelf.
class ProductSearchDialogWidget extends StatelessWidget {
  const ProductSearchDialogWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Consumer<ProductController>(
      builder: (context, searchedProductController, _) {
        final List<Product> found = searchedProductController.posProductList;

        return LavkooCardWidget(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: found.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(getTranslated('no_product_found', context)!,
                    style: robotoRegular.copyWith(fontSize: 14.5, color: palette.mutedText),
                  ),
                )
              : Column(children: [
                  for (int index = 0; index < found.length; index++) ...[
                    if (index > 0) Divider(height: 1, indent: 16, endIndent: 16, color: palette.border),
                    SearchedProductItemWidget(product: found[index]),
                  ],
                ]),
        );
      },
    );
  }
}
