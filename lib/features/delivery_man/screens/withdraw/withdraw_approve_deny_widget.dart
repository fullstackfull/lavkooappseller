import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';

import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Asks whether a delivery man is paid what he asks for, with a word to him if the seller has one.
class ApproveAndDenyWidget extends StatelessWidget {
  final String? title;
  final Function? onYesPressed;
  final TextEditingController? note;
  final bool isApprove;
  const ApproveAndDenyWidget({super.key, this.title, this.onYesPressed, this.note, this.isApprove = false});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Consumer<DeliveryManController>(builder: (context, deliveryManController, _) {
      return LavkooSheetWidget(
        title: title ?? '',
        actions: [
          CustomButtonWidget(
            btnTxt: getTranslated(isApprove ? 'approve' : 'deny', context),
            isLoading: deliveryManController.isLoading,
            backgroundColor: isApprove ? null : palette.error.withValues(alpha: .12),
            fontColor: isApprove ? null : palette.error,
            onTap: () => onYesPressed!(),
          ),
        ],
        child: LavkooFieldWidget(
          name: getTranslated('note_for_the_delivery_man', context)!,
          margin: EdgeInsets.zero,
          child: CustomTextFieldWidget(
            border: true,
            hintText: getTranslated('note', context),
            controller: note,
            maxLine: 3,
          ),
        ),
      );
    });
  }
}
