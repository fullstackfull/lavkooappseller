import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/attribute_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/variant_type_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_names_field_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/variation_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/add_product_section_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_controller.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// What the product differs in besides its colour, each with the variants it comes in.
class AttributeViewWidget extends StatelessWidget {
  final Product? product;
  final bool colorOn;
  final bool onlyQuantity;
  const AttributeViewWidget({super.key, required this.product, required this.colorOn, this.onlyQuantity = false});

  void _addVariant(BuildContext context, VariationController variations, int index) {
    final AttributeModel attribute = variations.attributeList![index];
    final String variant = attribute.controller.text.trim();

    if (variant.isEmpty) {
      showCustomSnackBarWidget(getTranslated('enter_a_variant_name', context), context, sanckBarType: SnackBarType.warning);
    } else if (attribute.variants.contains(variant)) {
      showCustomSnackBarWidget(getTranslated('variant_already_exist', context) ?? 'Variant already exists', context, sanckBarType: SnackBarType.warning);
    } else {
      attribute.controller.text = '';
      variations.addVariant(context, index, variant, product, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (onlyQuantity) return const SizedBox();

    return Consumer2<VariationController, AddProductController>(
      builder: (context, variations, _, __) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // The first attribute is the colour, which has a place of its own.
        Semantics(container: true, label: getTranslated('select_attribute', context), child: Wrap(spacing: 8, runSpacing: 8, children: [
          for (final (int index, AttributeModel attribute) in variations.attributeList!.indexed)
            if (index != 0)
              FilterChip(
                label: Text(attribute.attribute.name!),
                tooltip: '${getTranslated('attribute', context)}: ${attribute.attribute.name!}',
                selected: attribute.active,
                onSelected: (_) => variations.toggleAttribute(context, index, product),
              ),
        ])),
        if (variations.hasAttribute()) const SizedBox(height: 4),
        for (final (int index, AttributeModel attribute) in variations.attributeList!.indexed)
          if (index != 0 && attribute.active)
            Padding(
              padding: const EdgeInsets.only(top: 18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                ProductAddFieldWidget(
                  label: '${getTranslated('add_an_option_of', context)}: ${attribute.attribute.name!}',
                  controller: attribute.controller,
                  capitalization: TextCapitalization.words,
                  onAdd: (_) => _addVariant(context, variations, index),
                ),
                const SizedBox(height: 8),
                attribute.variants.isEmpty
                    ? Text(getTranslated('no_variant_added_yet', context)!,
                        style: robotoRegular.copyWith(fontSize: 13, color: LavkooPalette.of(context).error))
                    : ProductChosenWidget(
                        names: [for (final String? variant in attribute.variants) variant!],
                        onRemoved: (int place) => variations.removeVariant(context, index, place, product),
                      ),
              ]),
            ),
      ]),
    );
  }
}

/// The price and the stock of each variant or, where only the stock is being changed, its stock alone.
class AttributePricingWidget extends StatelessWidget {
  final Product? product;
  final bool colorOn;
  final bool onlyQuantity;
  const AttributePricingWidget({super.key, this.product, required this.colorOn, this.onlyQuantity = false});

  @override
  Widget build(BuildContext context) {
    return Consumer2<VariationController, AddProductController>(
      builder: (context, variations, _, __) {
        final List<Widget> rows = [
          for (int index = 0; index < variations.variantTypeList.length; index++) ...[
            if (index > 0) const Divider(height: 28),
            onlyQuantity ? _quantityAlone(context, variations, index) : _priceAndQuantity(context, variations, index),
          ],
        ];

        return onlyQuantity
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: rows)
            : AddProductSectionWidget(title: getTranslated('variation_wise_price', context)!, childrens: rows);
      },
    );
  }

  Widget _nameOf(BuildContext context, VariationController variations, int index) => Text(
        variations.variantTypeList[index].variantType,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: robotoMedium.copyWith(fontSize: 14.5, color: LavkooPalette.of(context).text),
      );

  Widget _quantityAlone(BuildContext context, VariationController variations, int index) => Row(children: [
        Expanded(flex: 3, child: _nameOf(context, variations, index)),
        const SizedBox(width: 12),
        Expanded(flex: 2, child: _quantity(context, variations, index)),
      ]);

  Widget _priceAndQuantity(BuildContext context, VariationController variations, int index) {
    final VariantTypeModel variant = variations.variantTypeList[index];

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _nameOf(context, variations, index),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(
          child: CustomTextFieldWidget(
            border: true,
            formProduct: true,
            hintText: getTranslated('price', context),
            controller: variant.controller,
            focusNode: variant.node,
            nextNode: index != variations.variantTypeList.length - 1 ? variations.variantTypeList[index + 1].node : null,
            textInputAction: TextInputAction.next,
            isAmount: true,
            textInputType: TextInputType.number,
            amountIcon: true,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: _quantity(context, variations, index)),
      ]),
    ]);
  }

  Widget _quantity(BuildContext context, VariationController variations, int index) {
    final VariantTypeModel variant = variations.variantTypeList[index];

    return CustomTextFieldWidget(
      border: true,
      formProduct: true,
      hintText: getTranslated('quantity', context),
      controller: variant.qtyController,
      focusNode: variant.qtyNode,
      textInputAction: index != variations.variantTypeList.length - 1 ? TextInputAction.next : TextInputAction.done,
      isAmount: true,
      amountIcon: false,
      textInputType: TextInputType.number,
      onChanged: (String cng) => variations.calculateVariationQuantity(),
    );
  }
}
