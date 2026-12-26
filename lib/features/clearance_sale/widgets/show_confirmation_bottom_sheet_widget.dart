import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/clearance_sale/controllers/clearance_sale_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

class ShowConfirmationBottomSheetWidget extends StatelessWidget {
  final bool isActive;
  const ShowConfirmationBottomSheetWidget ({super.key, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return LavkooSheetWidget(
      title: getTranslated('clearance_sale_confirmation', context)!,
      actions: [
        OutlinedButton(onPressed: () => Navigator.pop(context), child: Text(getTranslated('cancel', context)!)),
        FilledButton(
          onPressed: () async {
            final clearanceController = Provider.of<ClearanceSaleController>(context, listen: false);
            await clearanceController.updateConfigStatus(isActive ? 1 : 0);

            if (context.mounted) {
              Navigator.pop(context);
            }
          },
          child: Text(getTranslated('ok', context)!),
        ),
      ],
      child: Text(getTranslated('clearance_sale_customer_message', context)!,
          style: robotoRegular.copyWith(fontSize: 14.5, height: 1.7, color: LavkooPalette.of(context).mutedText)),
    );
  }
}
