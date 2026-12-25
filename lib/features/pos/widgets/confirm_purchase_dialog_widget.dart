import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_question_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';


class ConfirmPurchaseDialogWidget extends StatelessWidget {
  final Function? onYesPressed;
  const ConfirmPurchaseDialogWidget({super.key, required this.onYesPressed});

  @override
  Widget build(BuildContext context) {
    return LavkooQuestionWidget(
      no: getTranslated('cancel', context),
      onYes: () {
        onYesPressed!();
        Navigator.pop(context);
      },
      child: Text(getTranslated('confirm_purchase', context) ?? ''),
    );
  }
}
