import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// Takes a product out of the shop: says what goes with it and what stays, and tells in the same place what came of it.
class DeleteProductSheetWidget extends StatelessWidget {
  const DeleteProductSheetWidget({super.key, required this.product});

  final Product product;

  Future<String?> _delete() async {
    final BuildContext app = Get.context!;
    final ProductController products = app.read<ProductController>();
    final String? refusal = await products.deleteProduct(product.id);
    if (refusal == null && app.mounted) {
      products.getStockOutProductList(
          1, LocalizationController.apiLanguageCode(app));
      products.readPageOfProducts(app, 1);
    }
    return refusal;
  }

  @override
  Widget build(BuildContext context) => LavkooDeedSheetWidget(
        title:
            getTranslated('are_you_sure_want_to_delete_this_product', context)!,
        action: getTranslated('delete', context)!,
        icon: Icons.delete_outline_rounded,
        isGrave: true,
        strip: LavkooStrip.bottleLevel,
        done: getTranslated('product_deleted_successfully', context)!,
        refused: getTranslated('product_was_not_deleted', context)!,
        onDeed: _delete,
        about: (BuildContext context, bool isDone) => AnimatedOpacity(
          duration: LavkooMotion.of(context).duration,
          opacity: isDone ? .4 : 1,
          child: LavkooProductRowWidget(
              url: product.thumbnailFullUrl?.path ?? '',
              name: product.name,
              brand: product.brand?.name,
              padding: const EdgeInsets.only(bottom: 16)),
        ),
        child: Text(
            getTranslated('what_a_deleted_product_takes_along', context)!,
            style: LavkooType.note.copyWith(
                height: 1.6, color: LavkooPalette.of(context).secondText)),
      );
}
