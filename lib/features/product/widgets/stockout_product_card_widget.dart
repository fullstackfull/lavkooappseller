import 'package:syriacosmeticsmanger/features/product/widgets/product_actions_widget.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_row_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/limited_stock_product_update_dialog.dart';
import 'package:syriacosmeticsmanger/features/restock/controllers/restock_controller.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';

import '../../../localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';

class StockOutProductWidget extends StatefulWidget {
  final Product productModel;
  const StockOutProductWidget({super.key, required this.productModel});

  @override
  State<StockOutProductWidget> createState() => _StockOutProductWidgetState();
}

class _StockOutProductWidgetState extends State<StockOutProductWidget> {
  final TextEditingController _stockQuantityController = TextEditingController();

  @override
  void dispose() {
    _stockQuantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Product product = widget.productModel;

    return Slidable(
      key: ValueKey(product.id),
      startActionPane: _swipe(context),
      endActionPane: _swipe(context),
      child: ProductRowWidget(
        product: product,
        onStock: () => _showRestockDialog(context, Provider.of<RestockController>(context, listen: false)),
      ),
    );
  }

  ActionPane _swipe(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return ActionPane(
      motion: const ScrollMotion(),
      dragDismissible: false,
      children: [
        SlidableAction(
          onPressed: (_) => ProductActionsWidget.delete(widget.productModel),
          backgroundColor: Colors.transparent,
          foregroundColor: palette.error,
          icon: Icons.delete_outline_rounded,
          label: getTranslated('delete', context),
        ),
        SlidableAction(
          onPressed: (_) => ProductActionsWidget.edit(widget.productModel),
          backgroundColor: Colors.transparent,
          foregroundColor: palette.primary,
          icon: Icons.edit_outlined,
          label: getTranslated('edit', context),
        ),
      ],
    );
  }

  void _showRestockDialog(BuildContext context, RestockController productProvider) {
    showLavkooSheet(
      context,
      (BuildContext dialogContext) {
        return LimitedStockQuantityUpdateDialogWidget(
          stockQuantityController: _stockQuantityController,
          product: widget.productModel,
          title: getTranslated('product_variations', context),
          onYesPressed: () {
            bool isEmpty = false;

            if (productProvider.variationQuantityController.isNotEmpty) {
              for (int i = 0; i < productProvider.variationQuantityController.length; i++) {
                if (productProvider.variationQuantityController[i].text == '' && !isEmpty) {
                  isEmpty = true;
                }
              }
            }

            if (isEmpty) {
              showCustomSnackBarWidget(
                getTranslated('variation_quantity_is_required', context),
                sanckBarType: SnackBarType.error,
                context,
              );
            } else if (_stockQuantityController.text.toString().isEmpty) {
              showCustomSnackBarWidget(getTranslated('product_quantity_is_required', context), context);
              if (kDebugMode) {
                print(widget.productModel.id);
              }
            } else {
              productProvider.updateProductQuantity(
                context,
                widget.productModel.id,
                int.parse(_stockQuantityController.text.toString()),
                widget.productModel.variation!,
              );
            }
          },
        );
      },
    );
  }
}