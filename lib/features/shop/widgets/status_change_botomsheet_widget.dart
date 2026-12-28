import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Asks before the shop, or a way of being paid, is turned on or off: what it will look like then, what
/// comes of it, and a button named after the act.
class StatusChangeBottomSheetWidget extends StatelessWidget {
  const StatusChangeBottomSheetWidget({
    super.key,
    required this.title,
    required this.onYesPressed,
    this.subtitle,
    this.yes,
    this.above,
    this.isLoading = false,
  });

  final String title;
  final String? subtitle;

  /// What the button does, in words; "yes" where nothing is said.
  final String? yes;

  /// The thing itself as it will be afterwards.
  final Widget? above;
  final VoidCallback onYesPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return LavkooSheetWidget(
      title: title,
      actions: <Widget>[
        OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: Text(getTranslated('no', context)!)),
        LavkooBusyButtonWidget(
            text: yes ?? getTranslated('yes', context)!,
            isBusy: isLoading,
            onPressed: onYesPressed),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (above != null)
            Padding(
                padding: const EdgeInsets.only(bottom: 22),
                child: Center(child: above)),
          if (subtitle != null)
            Text(subtitle!,
                style: LavkooType.words(15, FontWeight.w400,
                        LavkooPalette.of(context).secondText)
                    .copyWith(height: 1.6)),
        ],
      ),
    );
  }
}
