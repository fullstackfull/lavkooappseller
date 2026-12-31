import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_actions_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_more_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_vessel_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_tab_view_screen.dart';
import 'package:syriacosmeticsmanger/features/barcode/controllers/barcode_controller.dart';
import 'package:syriacosmeticsmanger/features/barcode/screens/bar_code_generator_screen.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/delete_product_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What can be done with one product, each by its name instead of a picture to guess.
class ProductActionsWidget extends StatelessWidget {
  const ProductActionsWidget({super.key, required this.product, this.onStock});

  final Product product;

  /// Puts more of it in the shop, where the list it was opened from is about that.
  final VoidCallback? onStock;

  static void open(BuildContext context, Product product,
          {VoidCallback? onStock}) =>
      showLavkooSheet<void>(context,
          (_) => ProductActionsWidget(product: product, onStock: onStock));

  static void edit(Product product) =>
      Navigator.of(Get.context!).push(MaterialPageRoute<void>(
          builder: (_) =>
              AddProductTabView(product: product, fromHome: false)));

  static void oneLike(Product product) =>
      Navigator.of(Get.context!).push(MaterialPageRoute<void>(
          builder: (_) => AddProductTabView.oneLike(product)));

  static void barcode(Product product) {
    Navigator.of(Get.context!).push(MaterialPageRoute<void>(
        builder: (_) => BarCodeGenerateScreen(product: product)));
    Provider.of<BarcodeController>(Get.context!, listen: false)
        .setBarCodeQuantity(4);
  }

  static void delete(Product product) => showLavkooSheet<bool>(
      Get.context!, (_) => DeleteProductSheetWidget(product: product));

  @override
  Widget build(BuildContext context) {
    LavkooAction action(IconData icon, String name, VoidCallback onTap,
            {bool isDanger = false}) =>
        LavkooAction(
          icon: icon,
          name: getTranslated(name, context)!,
          isDanger: isDanger,
          onTap: () {
            Navigator.pop(context);
            onTap();
          },
        );

    return LavkooSheetWidget(
      title: getTranslated('the_product', context)!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _OnABoard(product: product),
          const SizedBox(height: 20),
          LavkooActionsWidget(actions: <LavkooAction>[
            if (onStock != null)
              action(Icons.add_box_outlined, 'update_stock', onStock!),
            action(Icons.edit_outlined, 'edit_product', () => edit(product)),
            action(
                Icons.copy_rounded, 'make_one_like_it', () => oneLike(product)),
            action(Icons.qr_code_2_rounded, 'bar_code_generator',
                () => barcode(product)),
            action(
                Icons.delete_outline_rounded, 'delete', () => delete(product),
                isDanger: true),
          ]),
        ],
      ),
    );
  }
}

/// The product taken off its shelf: its picture and its bottle on a board of their own.
class _OnABoard extends StatelessWidget {
  const _OnABoard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
          border: Border(
              bottom: BorderSide(color: palette.strongBorder, width: 1.5))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          LavkooPhotoWidget(
              url: product.thumbnailFullUrl?.path ?? '',
              width: 78,
              height: 94,
              corners: const BorderRadius.vertical(top: Radius.circular(39))),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: LavkooProductNameWidget(
                  name: product.name, brand: product.brand?.name, maxLines: 4),
            ),
          ),
          if (product.productType != 'digital')
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 10),
              child: LavkooVesselWidget(
                  product: product.id,
                  left: product.currentStock ?? 0,
                  limit: context.select<ShopController?, int>(
                      (ShopController? shops) =>
                          shops?.shopModel?.reorderLevel ?? 0),
                  height: 74),
            ),
        ],
      ),
    );
  }
}
