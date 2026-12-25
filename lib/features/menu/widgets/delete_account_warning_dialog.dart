import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

class DeleteAccountWarningDialogWidget extends StatelessWidget {
  const DeleteAccountWarningDialogWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return AlertDialog(
      backgroundColor: palette.surface,
      icon: Icon(Icons.warning_amber_rounded, size: 32, color: palette.warning),
      title: Text(getTranslated('warning', context) ?? '', style: robotoBold.copyWith(fontSize: 18, color: palette.text)),
      content: Text(getTranslated('please_check_before_delete_your', context) ?? '',
        style: robotoRegular.copyWith(fontSize: 14.5, height: 1.6, color: palette.mutedText),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(getTranslated('close', context) ?? '')),
      ],
    );
  }
}
