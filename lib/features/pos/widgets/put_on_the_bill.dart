import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/cart_model.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/product_variation_selection_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What the counter has to know of a product before it is sold.
extension AtTheCounter on Product {
  bool get isDigital => productType == 'digital';

  /// Files are never used up.
  bool get isSoldOut => !isDigital && (currentStock ?? 0) < 1;

  /// It comes in shades, sizes or kinds of files, and one of them has to be chosen.
  bool get hasKinds =>
      (variation?.isNotEmpty ?? false) ||
      (digitalProductFileTypes?.isNotEmpty ?? false) ||
      (isDigital && digitalProductExtensions != null);
}

/// Puts one more of a product on the bill, or asks first which of its kinds it is.
void putOnTheBill(BuildContext context, Product product) {
  if (product.hasKinds) {
    showLavkooSheet<void>(
        context, (_) => CartBottomSheetWidget(product: product));
  } else if (product.isSoldOut) {
    showCustomSnackBarWidget(getTranslated('out_of_stock', context), context,
        isToaster: true, sanckBarType: SnackBarType.warning);
  } else {
    Provider.of<CartController>(context, listen: false)
        .addToCart(context, CartModel.of(product));
  }
}
