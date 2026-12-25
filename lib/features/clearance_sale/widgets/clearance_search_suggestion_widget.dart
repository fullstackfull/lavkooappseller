import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/controllers/clearance_sale_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/clearance_product_head_widget.dart';

/// Finds a product by its name and puts it in the list of the ones to add.
class SearchSuggestion extends StatefulWidget {
  final int? id;
  const SearchSuggestion({super.key, this.id});

  @override
  State<SearchSuggestion> createState() => _SearchSuggestionState();
}

class _SearchSuggestionState extends State<SearchSuggestion> {
  TextEditingController searchController = TextEditingController();
  FocusNode searchFocusNode = FocusNode();

  void _askForAName() => showCustomSnackBarWidget(getTranslated('enter_somethings', context), context);

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Consumer<ClearanceSaleController>(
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
                // _debounce.run(() async {
                // });

                await clearanceController.getSearchProductList(
                    Provider.of<ProfileController>(context, listen: false)
                        .userId
                        .toString(),
                    1,
                    context,
                    LocalizationController.apiLanguageCode(context),
                    textEditingValue.text,
                    reload: false);

                if (textEditingValue.text.isEmpty ||
                    clearanceController.sellerProductModel?.products == null) {
                  return const Iterable<Product>.empty();
                } else {
                  Iterable<Product> matchingProducts = clearanceController
                      .sellerProductModel!.products!
                      .where((product) => (product.name!
                              .toLowerCase()
                              .contains(textEditingValue.text.toLowerCase()) &&
                          (!clearanceController.selectedProductIds!
                              .contains(product.id))));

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
                          onTap: () {
                            searchFocusNode.unfocus();
                            searchController.clear();
                            clearanceController.setSelectedProduct(product, index);
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: ClearanceProductHeadWidget(
                              product: product,
                              price: PriceConverter.convertPrice(context, product.unitPrice,
                                  discount: product.discount, discountType: product.discountType, money: product.money),
                              oldPrice: product.discount! > 0
                                  ? PriceConverter.convertPrice(context, product.unitPrice, money: product.money)
                                  : null,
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
