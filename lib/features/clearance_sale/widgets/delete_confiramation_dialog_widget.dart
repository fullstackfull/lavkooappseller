import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/controllers/clearance_sale_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';

class DeleteConfirmationDialogWidget extends StatelessWidget {
  final int? clearanceId;
  final int? index;
  const DeleteConfirmationDialogWidget(this.clearanceId, this.index, {super.key});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooSheetWidget(
      title: clearanceId == null ? getTranslated('are_you_sure_remove_all_item', context)! : getTranslated('are_you_sure_remove_this_item', context)!,
      actions: [
        OutlinedButton(onPressed: () => Navigator.pop(context), child: Text(getTranslated('no', context)!)),
        Consumer<ClearanceSaleController>(
          builder: (context, clearanceController, child) => FilledButton(
            style: FilledButton.styleFrom(backgroundColor: palette.error),
            onPressed: clearanceController.isLoading ? null : () async {
              if(clearanceId != null) {
                await Provider.of<ClearanceSaleController>(context,listen: false).deleteClearanceSaleProductList(clearanceId, index);
              } else {
                await Provider.of<ClearanceSaleController>(context,listen: false).deleteClearanceSaleAllProduct();
              }
              Navigator.of(Get.context!).pop();
            },
            child: Text(getTranslated('yes', context)!),
          ),
        ),
      ],
      child: Text(clearanceId == null ? getTranslated('once_you_remove_all_item', context)! : getTranslated('once_you_remove_the_item', context)!,
          style: robotoRegular.copyWith(fontSize: 14.5, height: 1.7, color: palette.mutedText)),
    );
  }
}
