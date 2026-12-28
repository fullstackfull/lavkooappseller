import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Asks whether a delivery man is paid what he asks for, with a word to him if the seller has one.
class ApproveAndDenyWidget extends StatelessWidget {
  const ApproveAndDenyWidget(
      {super.key,
      this.title,
      this.onYesPressed,
      this.note,
      this.isApprove = false,
      this.about});

  final String? title;
  final Function? onYesPressed;
  final TextEditingController? note;
  final bool isApprove;

  /// Who asks and how much, which stays in sight while one answers.
  final Widget? about;

  @override
  Widget build(BuildContext context) {
    final DeliveryManController riders = context.watch<DeliveryManController>();
    final String action = getTranslated(isApprove ? 'approve' : 'deny', context)!;

    return LavkooSheetWidget(
      title: title ?? '',
      actions: <Widget>[
        if (isApprove)
          LavkooBusyButtonWidget(
            text: action,
            icon: Icons.check_rounded,
            isBusy: riders.isLoading,
            onPressed: () => onYesPressed!(),
          )
        else
          LavkooGraveButtonWidget(
            text: action,
            icon: Icons.close_rounded,
            isBusy: riders.isLoading,
            onPressed: () => onYesPressed!(),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (about != null) ...<Widget>[about!, const SizedBox(height: 18)],
          LavkooFieldWidget(
            name: getTranslated('note_for_the_delivery_man', context)!,
            margin: EdgeInsets.zero,
            child: CustomTextFieldWidget(
              border: true,
              hintText: getTranslated('note', context),
              controller: note,
              maxLine: 3,
            ),
          ),
        ],
      ),
    );
  }
}
