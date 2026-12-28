import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/cart_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/cart_model.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_choice.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_choice_head_widget.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_rack_widget.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/helper/product_helper.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The shades, sizes or files of a product at the counter. One touch puts one on the bill; what is on it stands at the
/// foot, to be read out to the customer.
class CartBottomSheetWidget extends StatefulWidget {
  const CartBottomSheetWidget({super.key, required this.product});

  final Product? product;

  @override
  CartBottomSheetWidgetState createState() => CartBottomSheetWidgetState();
}

class CartBottomSheetWidgetState extends State<CartBottomSheetWidget> {
  late final double _rating =
      ProductHelper.getApprovedReviewAverage(widget.product!.reviews);

  Product get _product => widget.product!;

  int _placeOf(CartController till, ProductChoice choice) =>
      till.lines.indexWhere(CartModel.of(_product, choice: choice).isTheSameAs);

  int _takenOf(CartController till, ProductChoice choice) {
    final int place = _placeOf(till, choice);

    return place < 0 ? 0 : till.lines[place].quantity ?? 0;
  }

  void _take(CartController till, ProductChoice choice, int quantity) {
    if (quantity == 0) return till.removeFromCart(_placeOf(till, choice));

    till.addToCart(
        context, CartModel.of(_product, choice: choice, quantity: quantity),
        updateToCart: true);
  }

  @override
  Widget build(BuildContext context) {
    final CartController till = context.watch<CartController>();
    final Iterable<CartModel> onTheBill = till.lines
        .where((CartModel line) => line.product?.id == _product.id);

    return LavkooSheetWidget(
      title: getTranslated('what_the_customer_takes', context)!,
      above: LavkooGrowWidget(
        child: onTheBill.isEmpty
            ? const SizedBox(width: double.infinity)
            : _OnTheBill(lines: onTheBill),
      ),
      actions: <Widget>[
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(getTranslated('done', context)!),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ProductChoiceHeadWidget(product: _product, rating: _rating),
          const SizedBox(height: 14),
          ProductRackWidget(
            product: _product,
            quantityOf: (ProductChoice choice) => _takenOf(till, choice),
            onChanged: (ProductChoice choice, int quantity) =>
                _take(till, choice, quantity),
          ),
        ],
      ),
    );
  }
}

/// How many pieces of the product are on the bill and what they come to.
class _OnTheBill extends StatelessWidget {
  const _OnTheBill({required this.lines});

  final Iterable<CartModel> lines;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int pieces = lines.fold(
        0, (int sum, CartModel line) => sum + (line.quantity ?? 0));
    final double toPay =
        lines.fold(0, (double sum, CartModel line) => sum + line.toPay);

    return LavkooFairLineWidget(
      words: Text('${getTranslated('on_the_bill', context)}: $pieces',
          style: LavkooType.label.copyWith(color: palette.secondText)),
      figure: LavkooFigureText(PriceConverter.convertPrice(context, toPay),
          size: 22, color: palette.text),
    );
  }
}
