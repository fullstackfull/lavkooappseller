import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/confirmation_dialog_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_actions_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_more_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_product_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_tab_view_screen.dart';
import 'package:syriacosmeticsmanger/features/barcode/controllers/barcode_controller.dart';
import 'package:syriacosmeticsmanger/features/barcode/screens/bar_code_generator_screen.dart';
import 'package:syriacosmeticsmanger/features/product/controllers/product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/filter_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';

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

  static void barcode(Product product) {
    Navigator.of(Get.context!).push(MaterialPageRoute<void>(
        builder: (_) => BarCodeGenerateScreen(product: product)));
    Provider.of<BarcodeController>(Get.context!, listen: false)
        .setBarCodeQuantity(4);
  }

  static void delete(Product product) {
    showDialog<void>(
      context: Get.context!,
      builder: (BuildContext context) => ConfirmationDialogWidget(
        icon: Images.deleteProduct,
        description:
            getTranslated('are_you_sure_want_to_delete_this_product', context),
        onYesPressed: () async {
          final ProductController products =
              Provider.of<ProductController>(Get.context!, listen: false);
          final String language =
              LocalizationController.apiLanguageCode(Get.context!);
          await products.deleteProduct(context, product.id);
          products.getStockOutProductList(1, language);
          products.getSellerProductList(
              Provider.of<ProfileController>(Get.context!, listen: false)
                  .userInfoModel!
                  .id
                  .toString(),
              1,
              language,
              '',
              filterSearchModel: FilterModel(reload: true));
        },
      ),
    );
  }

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
          LavkooProductRowWidget(
            url: product.thumbnailFullUrl?.path ?? '',
            name: product.name,
            brand: product.brand?.name,
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: 20),
          LavkooActionsWidget(actions: <LavkooAction>[
            if (onStock != null)
              action(Icons.add_box_outlined, 'update_stock', onStock!),
            action(Icons.edit_outlined, 'edit_product', () => edit(product)),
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
