import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/order_edit/controllers/order_edit_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_choice_head_widget.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_rack_widget.dart';
import 'package:syriacosmeticsmanger/helper/product_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The shades and sizes of a product, each to be put into the order that is being changed with one touch.
class EditProductCartBottomSheetWidget extends StatefulWidget {
  const EditProductCartBottomSheetWidget({super.key, required this.product});

  final Product? product;

  @override
  EditProductCartBottomSheetWidgetState createState() =>
      EditProductCartBottomSheetWidgetState();
}

class EditProductCartBottomSheetWidgetState
    extends State<EditProductCartBottomSheetWidget> {
  late final double _rating =
      ProductHelper.getApprovedReviewAverage(widget.product!.reviews);

  @override
  Widget build(BuildContext context) {
    final OrderEditController order = context.watch<OrderEditController>();
    final Product product = widget.product!;

    return LavkooSheetWidget(
      title: getTranslated('add_to_order', context)!,
      actions: <Widget>[
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(getTranslated('done', context)!),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ProductChoiceHeadWidget(product: product, rating: _rating),
          const SizedBox(height: 14),
          ProductRackWidget(
            product: product,
            first: product.minimumOrderQty ?? 1,
            quantityOf: (choice) => order.quantityOf(product, choice),
            onChanged: (choice, int quantity) =>
                order.addToCart(product, choice, quantity),
          ),
        ],
      ),
    );
  }
}
