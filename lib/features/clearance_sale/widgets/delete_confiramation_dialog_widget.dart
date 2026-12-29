import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/controllers/clearance_sale_controller.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/widgets/sale_tags_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Asks before a product, or every product, is taken out of the sale. The sheet stays while the shop is asked, and closes with
/// its answer.
class DeleteConfirmationDialogWidget extends StatelessWidget {
  final int? clearanceId;
  final int? index;
  const DeleteConfirmationDialogWidget(this.clearanceId, this.index,
      {super.key});

  Future<void> _takeOut(BuildContext context) async {
    final ClearanceSaleController sale =
        Provider.of<ClearanceSaleController>(context, listen: false);
    if (clearanceId == null) {
      await sale.deleteClearanceSaleAllProduct();
    } else {
      await sale.deleteClearanceSaleProductList(clearanceId, index);
    }
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bool isEveryOne = clearanceId == null;

    return LavkooSheetWidget(
      title: getTranslated(
          isEveryOne
              ? 'are_you_sure_remove_all_item'
              : 'are_you_sure_remove_this_item',
          context)!,
      actions: <Widget>[
        OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: Text(getTranslated('cancel', context)!)),
        Consumer<ClearanceSaleController>(
          builder: (BuildContext context, ClearanceSaleController sale, _) =>
              LavkooGraveButtonWidget(
            text: getTranslated('take_out_of_the_sale', context)!,
            onPressed: sale.isLoading ? null : () => _takeOut(context),
          ),
        ),
      ],
      child: LavkooSaleTagsWidget(
        tags: isEveryOne ? 3 : 1,
        isOn: false,
        words: getTranslated(
            isEveryOne ? 'once_you_remove_all_item' : 'once_you_remove_the_item',
            context)!,
      ),
    );
  }
}
