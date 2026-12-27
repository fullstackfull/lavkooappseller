import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Asks before something that cannot be taken back: what is about to happen, and a button named after it.
class LavkooAskWidget extends StatelessWidget {
  const LavkooAskWidget(
      {super.key,
      required this.title,
      required this.note,
      required this.action,
      required this.onYes});

  final String title;
  final String note;
  final String action;
  final VoidCallback onYes;

  static Future<void> show(BuildContext context,
          {required String title,
          required String note,
          required String action,
          required VoidCallback onYes}) =>
      showLavkooSheet<void>(
          context,
          (_) => LavkooAskWidget(
              title: title, note: note, action: action, onYes: onYes));

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooSheetWidget(
      title: title,
      actions: <Widget>[
        CustomButtonWidget(
          btnTxt: getTranslated('cancel', context),
          backgroundColor: palette.surfaceAlt,
          fontColor: palette.text,
          onTap: () => Navigator.pop(context),
        ),
        CustomButtonWidget(
          btnTxt: action,
          backgroundColor: palette.error.withValues(alpha: .12),
          fontColor: palette.error,
          onTap: () {
            Navigator.pop(context);
            onYes();
          },
        ),
      ],
      child: Text(note,
          style: robotoRegular.copyWith(
              fontSize: 14.5, height: 1.6, color: palette.mutedText)),
    );
  }
}
