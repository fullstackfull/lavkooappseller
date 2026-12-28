import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/restock/controllers/restock_controller.dart';
import 'package:syriacosmeticsmanger/features/restock/widgets/stock_quantities_widget.dart';

/// Puts more of a product that runs out on the shelf.
class LimitedStockQuantityUpdateDialogWidget extends StatelessWidget {
  const LimitedStockQuantityUpdateDialogWidget(
      {super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) => StockQuantitiesWidget(
        product: product,
        onSave: (int total) => context
            .read<RestockController>()
            .updateProductQuantity(context, product.id, total,
                product.variation ?? const <Variation>[]),
      );
}
