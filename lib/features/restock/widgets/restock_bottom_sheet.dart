import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/restock/controllers/restock_controller.dart';
import 'package:syriacosmeticsmanger/features/restock/domain/models/restock_product_model.dart';
import 'package:syriacosmeticsmanger/features/restock/widgets/stock_quantities_widget.dart';

/// Puts a product back on the shelf that buyers asked for, and tells which of its choices they wait for.
class RestockSheetWidget extends StatelessWidget {
  const RestockSheetWidget({super.key, required this.request});

  final Data request;

  @override
  Widget build(BuildContext context) {
    final Product product = request.product!;

    return StockQuantitiesWidget(
      product: product,
      asked: request.variantKeys ?? const <String>[],
      onSave: (int total) => context
          .read<RestockController>()
          .updateRestockProductQuantity(context, product.id, total,
              product.variation ?? const <Variation>[]),
    );
  }
}
