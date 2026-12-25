import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/ai/widgets/ai_fill_button_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The foot of a step of the product form: back, and on. While the assistant fills the step in from a
/// picture it says so instead.
class AddProductFootWidget extends StatelessWidget {
  const AddProductFootWidget({
    super.key,
    required this.actionText,
    required this.onAction,
    this.onBack,
    this.isBusy = false,
    this.isAiAtWork = false,
  });

  final String actionText;
  final VoidCallback? onAction;
  final VoidCallback? onBack;
  final bool isBusy;
  final bool isAiAtWork;

  @override
  Widget build(BuildContext context) {
    if (isAiAtWork) {
      return LavkooBottomBarWidget(children: <Widget>[
        Row(children: <Widget>[
          Expanded(
            child: Text(
                getTranslated('ai_is_generating_product_details', context) ??
                    '',
                style: robotoMedium.copyWith(
                    fontSize: 13,
                    height: 1.5,
                    color: LavkooPalette.of(context).text)),
          ),
          const SizedBox(width: 12),
          const AiAtWorkWidget(),
        ]),
      ]);
    }

    return LavkooBottomBarWidget(children: <Widget>[
      if (onBack != null)
        OutlinedButton(
            onPressed: isBusy ? null : onBack,
            child: Text(getTranslated('go_back', context) ?? '')),
      LavkooBusyButtonWidget(
          text: actionText, onPressed: onAction, isBusy: isBusy),
    ]);
  }
}
