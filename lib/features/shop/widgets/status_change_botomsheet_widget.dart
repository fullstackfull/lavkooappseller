import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// Asks before the shop, or a way of being paid, is turned on or off, and says what will come of it.
class StatusChangeBottomSheetWidget extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Function onYesPressed;
  final Function onNoPressed;
  final bool? isLoading;
  const StatusChangeBottomSheetWidget({
    super.key,
    required this.title,
    this.subtitle,
    required this.onYesPressed,
    required this.onNoPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: LavkooPalette.of(context).surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(LavkooShape.glass)),
      child: LavkooSheetWidget(
        title: title,
        actions: [
          CustomButtonWidget(
            backgroundColor: LavkooPalette.of(context).mutedText,
            btnTxt: getTranslated('no', context),
            onTap: () => Navigator.pop(context),
          ),
          CustomButtonWidget(
            isLoading: isLoading ?? false,
            btnTxt: getTranslated('yes', context),
            onTap: onYesPressed,
          ),
        ],
        child: Text(
          subtitle ?? '',
          style: robotoRegular.copyWith(fontSize: 14.5, height: 1.6, color: LavkooPalette.of(context).mutedText),
        ),
      ),
    );
  }
}
