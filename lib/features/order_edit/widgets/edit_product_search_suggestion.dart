import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_loader_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/order_edit/controllers/order_edit_controller.dart';
import 'package:syriacosmeticsmanger/features/order_edit/widgets/edit%20_product_bottomsheet.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_head_widget.dart';

/// Finds a product by its name and adds it to the order, asking for its size or colour when it has them.
class EditProductSearchSuggestion extends StatefulWidget {
  final int? id;
  const EditProductSearchSuggestion({super.key,  this.id});
  @override
  State<EditProductSearchSuggestion> createState() => _EditProductSearchSuggestionState();
}

class _EditProductSearchSuggestionState extends State<EditProductSearchSuggestion> {
  TextEditingController searchController = TextEditingController();
  FocusNode searchFocusNode = FocusNode();

  void _askForAName() => showCustomSnackBarWidget(getTranslated('enter_somethings', context), context);

  Future<void> _add(Product product, OrderEditController orderEditController) async {
    searchFocusNode.unfocus();
    searchController.clear();
    if(product.productType == 'digital') {
      showCustomSnackBarWidget(getTranslated('digital_product_not_allowed', context), context, sanckBarType: SnackBarType.warning);
    } else if (product.productType == 'physical' && product.variation != null && product.variation!.isNotEmpty) {
      showLavkooSheet(context, (_) => EditProductCartBottomSheetWidget(product: product, orderId: widget.id));
    } else {
      orderEditController.addToCart(product);

      showDialog(context: context, builder: (ctx)  => const CustomLoaderWidget(), barrierDismissible: false);
      await orderEditController.editOrderValidation(widget.id ?? 0);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(Get.context!).pop();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Consumer<OrderEditController>(
        builder: (context, clearanceController, _) => LayoutBuilder(
          builder: (context, space) => Autocomplete<Product>(
            fieldViewBuilder: (context, controller, focusNode, onEditingComplete) {
              searchController = controller;
              searchFocusNode = focusNode;

              return TextFormField(
                controller: searchController,
                focusNode: searchFocusNode,
                textInputAction: TextInputAction.search,
                onChanged: (val) {
                  if (val.isEmpty) clearanceController.emptySearchListAddList();
                },
                onFieldSubmitted: (value) {
                  if (controller.text.trim().isEmpty) _askForAName();
                },
                style: robotoRegular.copyWith(fontSize: 14.5, color: palette.text),
                decoration: InputDecoration(
                  isDense: true,
                  fillColor: palette.surface,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  hintText: getTranslated('search_products', context),
                  prefixIcon: IconButton(
                    tooltip: getTranslated('search', context),
                    icon: Icon(Icons.search_rounded, color: palette.primary, size: 22),
                    onPressed: () => controller.text.trim().isNotEmpty ? focusNode.unfocus() : _askForAName(),
                  ),
                  suffixIcon: ListenableBuilder(
                    listenable: controller,
                    builder: (context, _) => controller.text.isEmpty
                        ? const SizedBox()
                        : IconButton(
                            tooltip: getTranslated('clear', context),
                            icon: Icon(Icons.close_rounded, color: palette.mutedText, size: 20),
                            onPressed: controller.clear,
                          ),
                  ),
                ),
              );
            },

            optionsBuilder: (TextEditingValue textEditingValue) async {
                  await clearanceController.getSearchProductList(
                    Provider.of<ProfileController>(context, listen: false).userId.toString(), widget.id.toString(),
                    1,  LocalizationController.apiLanguageCode(context), textEditingValue.text, reload: false
                  );

                  if (textEditingValue.text.isEmpty || clearanceController.sellerProductModel?.products == null) {
                    return const Iterable<Product>.empty();
                  } else {
                    Iterable<Product> matchingProducts = clearanceController.sellerProductModel!.products!.where(
                      (product) => (product.name!.toLowerCase().contains(textEditingValue.text.toLowerCase()) &&
                        (!(clearanceController.cartList.any((item) => item.product!.id! == product.id  && !(product.variation != null && product.variation!.isNotEmpty)))) &&
                        (product.requestStatus == 1)
                    ));

                    return matchingProducts;
                  }
                },
            optionsViewOpenDirection: OptionsViewOpenDirection.down,
            optionsViewBuilder: (context, Function(Product) onSelected, options) => Align(
              alignment: AlignmentDirectional.topStart,
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Material(
                  elevation: 6,
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(LavkooShape.inner),
                  clipBehavior: Clip.antiAlias,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: space.maxWidth, maxHeight: MediaQuery.of(context).size.height * 0.5),
                    child: ListView.separated(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: options.length,
                      separatorBuilder: (context, index) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final product = options.elementAt(index);

                        return InkWell(
                          onTap: () => _add(product, clearanceController),
                          child: Opacity(
                            opacity: product.productType == 'digital' ? 0.5 : 1.0,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: ProductHeadWidget(
                                product: product,
                                price: PriceConverter.convertPrice(context, product.unitPrice,
                                    discount: product.discount, discountType: product.discountType),
                                oldPrice: product.discount! > 0
                                    ? PriceConverter.convertPrice(context, product.unitPrice)
                                    : null,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
