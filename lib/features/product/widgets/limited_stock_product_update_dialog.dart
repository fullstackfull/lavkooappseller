import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/variation_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/restock/controllers/restock_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/controllers/localization_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/restock/widgets/stock_quantities_widget.dart';


class LimitedStockQuantityUpdateDialogWidget extends StatefulWidget {
  final String? title;
  final Function onYesPressed;
  final TextEditingController? note;
  final TextEditingController? stockQuantityController;
  final Product? product;
  const LimitedStockQuantityUpdateDialogWidget({super.key, this.title, required this.onYesPressed, this.note, this.product, this.stockQuantityController});

  @override
  State<LimitedStockQuantityUpdateDialogWidget> createState() => _LimitedStockQuantityUpdateDialogWidgetState();
}

class _LimitedStockQuantityUpdateDialogWidgetState extends State<LimitedStockQuantityUpdateDialogWidget> {
  void _load(){
    String languageCode = LocalizationController.apiLanguageCode(context);
    Provider.of<SplashController>(context,listen: false).getColorList();
    Provider.of<VariationController>(context,listen: false).getAttributeList(context, widget.product, languageCode);
  }

  @override
  void initState() {
    _load();
    Provider.of<RestockController>(context,listen: false).setCurrentStock(widget.product!.currentStock.toString());
    Provider.of<RestockController>(context,listen: false).initVariationController(widget.product!.variation ?? []);
    widget.stockQuantityController!.text = Provider.of<RestockController>(context, listen: false).totalQuantityController.text;
    super.initState();
  }


  @override
  Widget build(BuildContext context) {
    return Consumer<RestockController>(
      builder: (context, restockController, child) {
        if (widget.product?.variation?.isNotEmpty ?? false) {
          widget.stockQuantityController!.text = restockController.totalQuantityController.text;
        }

        return StockQuantitiesWidget(
          title: (widget.product?.variation?.isNotEmpty ?? false) ? widget.title! : getTranslated('update_quantity', context)!,
          product: widget.product!,
          totalName: getTranslated('total_quantity', context)!,
          saveName: getTranslated('update_quantity', context)!,
          total: widget.stockQuantityController!,
          variations: restockController,
          isBusy: restockController.isLoading,
          onSave: () => widget.onYesPressed(),
        );
      },
    );
  }
}
