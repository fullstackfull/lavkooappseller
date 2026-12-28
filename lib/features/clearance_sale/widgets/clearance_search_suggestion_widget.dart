import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/controllers/clearance_sale_controller.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/sale_product_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Finds a product by its name and puts it among the ones to add.
class SearchSuggestion extends StatelessWidget {
  const SearchSuggestion({super.key});

  Future<Iterable<Product>> _find(
      BuildContext context, ClearanceSaleController sale, String name) async {
    await sale.getSearchProductList(
        '${Provider.of<ProfileController>(context, listen: false).userId}',
        1,
        context,
        LocalizationController.apiLanguageCode(context),
        name,
        reload: false);
    if (name.isEmpty) return const Iterable<Product>.empty();

    // The server searched: a product it found by its other name is a match too.
    return (sale.sellerProductModel?.products ?? const <Product>[]).where(
        (Product product) => !sale.selectedProductIds!.contains(product.id));
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: LayoutBuilder(
          builder: (_, BoxConstraints space) => Consumer<ClearanceSaleController>(
            builder: (BuildContext context, ClearanceSaleController sale, _) =>
                Autocomplete<Product>(
              displayStringForOption: (_) => '',
              optionsBuilder: (TextEditingValue typed) =>
                  _find(context, sale, typed.text),
              onSelected: (Product product) =>
                  sale.setSelectedProduct(product, 0),
              fieldViewBuilder: (_, TextEditingController typed,
                      FocusNode focus, __) =>
                  _Field(
                      typed: typed,
                      focus: focus,
                      onEmpty: sale.emptySearchListAddList),
              optionsViewBuilder: (_, ValueChanged<Product> onChosen,
                      Iterable<Product> found) =>
                  _Found(
                      found: found.toList(),
                      width: space.maxWidth,
                      onChosen: (Product product) {
                        FocusManager.instance.primaryFocus?.unfocus();
                        onChosen(product);
                      }),
            ),
          ),
        ),
      );
}

class _Field extends StatelessWidget {
  const _Field(
      {required this.typed, required this.focus, required this.onEmpty});

  final TextEditingController typed;
  final FocusNode focus;
  final VoidCallback onEmpty;

  void _search(BuildContext context) {
    if (typed.text.trim().isEmpty) {
      showCustomSnackBarWidget(
          getTranslated('enter_somethings', context), context);
    } else {
      focus.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return TextFormField(
      controller: typed,
      focusNode: focus,
      textInputAction: TextInputAction.search,
      onChanged: (String name) {
        if (name.isEmpty) onEmpty();
      },
      onFieldSubmitted: (_) => _search(context),
      style: LavkooType.words(15, FontWeight.w500, palette.text),
      decoration: InputDecoration(
        fillColor: palette.surface,
        hintText: getTranslated('search_products', context),
        prefixIcon: IconButton(
          tooltip: getTranslated('search', context),
          icon: Icon(Icons.search_rounded, color: palette.accent, size: 22),
          onPressed: () => _search(context),
        ),
        suffixIcon: ListenableBuilder(
          listenable: typed,
          builder: (_, __) => typed.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: getTranslated('clear', context),
                  icon: Icon(Icons.close_rounded,
                      color: palette.mutedText, size: 20),
                  onPressed: typed.clear,
                ),
        ),
      ),
    );
  }
}

/// The products that bear the name, on a sheet of paper under the field.
class _Found extends StatelessWidget {
  const _Found(
      {required this.found, required this.width, required this.onChosen});

  final List<Product> found;
  final double width;
  final ValueChanged<Product> onChosen;

  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.topStart,
        child: Container(
          width: width,
          margin: const EdgeInsets.only(top: 8),
          constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * .5),
          clipBehavior: Clip.antiAlias,
          decoration: LavkooShape.paper(context),
          child: Material(
            type: MaterialType.transparency,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 6),
              shrinkWrap: true,
              itemCount: found.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, indent: 18, endIndent: 18),
              itemBuilder: (_, int index) {
                final Product product = found[index];

                return LavkooPressWidget(
                  onTap: () => onChosen(product),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    child: SaleProductWidget(
                      product: product,
                      price: PriceConverter.convertPrice(
                          context, product.unitPrice,
                          discount: product.discount,
                          discountType: product.discountType,
                          money: product.money),
                      oldPrice: product.discount! > 0
                          ? PriceConverter.convertPrice(
                              context, product.unitPrice,
                              money: product.money)
                          : null,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
}
