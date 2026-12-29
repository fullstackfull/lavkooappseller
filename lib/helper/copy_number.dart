import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Puts [number] where it can be pasted from, and says that it is there.
Future<void> copyNumber(BuildContext context, String number) async {
  await Clipboard.setData(ClipboardData(text: number));
  if (!context.mounted) return;
  showCustomSnackBarWidget(getTranslated('number_was_copied', context), context,
      isToaster: true, isError: false);
}
