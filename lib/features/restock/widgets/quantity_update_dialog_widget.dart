import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/variation_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_controller.dart';
import 'package:syriacosmeticsmanger/features/restock/widgets/stock_quantities_widget.dart';


class QuantityUpdateDialogWidget extends StatefulWidget {
  final String? title;
  final Function onYesPressed;
  final TextEditingController? note;
  final TextEditingController? stockQuantityController;
  final Product? product;
  const QuantityUpdateDialogWidget({super.key, this.title, required this.onYesPressed, this.note, this.product, this.stockQuantityController});

  @override
  State<QuantityUpdateDialogWidget> createState() => _QuantityUpdateDialogWidgetState();
}

class _QuantityUpdateDialogWidgetState extends State<QuantityUpdateDialogWidget> {
  void _load(){
    String languageCode = LocalizationController.apiLanguageCode(context);
    Provider.of<VariationController>(context,listen: false).getAttributeList(context, widget.product, languageCode);
  }

  @override
  void initState() {
    _load();
    Provider.of<VariationController>(context,listen: false).setCurrentStock(widget.product!.currentStock.toString());
    widget.stockQuantityController!.text = widget.product?.currentStock.toString() ?? '0';
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AddProductController>(
      builder: (context, productController, child) => StockQuantitiesWidget(
        title: getTranslated('update_quantity', context)!,
        product: widget.product!,
        totalName: getTranslated('main_stock', context)!,
        saveName: getTranslated('update', context)!,
        total: widget.stockQuantityController!,
        isBusy: productController.isLoading,
        onSave: () => widget.onYesPressed(),
      ),
    );
  }
}
