import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_toast_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'custom_toast.dart';

enum SnackBarType {
  error,
  warning,
  success,
}

void showCustomSnackBarWidget(String? message, BuildContext? context, {bool isError = true, bool isToaster = false, SnackBarType? sanckBarType}) {
    final scaffold = ScaffoldMessenger.of(context ?? Get.context!);
    final SnackBarType kind = sanckBarType ?? (isError ? SnackBarType.error : SnackBarType.success);
    switch (kind) {
      case SnackBarType.success:
        LavkooHaptics.success();
      case SnackBarType.warning:
        LavkooHaptics.warning();
      case SnackBarType.error:
        LavkooHaptics.error();
    }
    // The last word counts: it does not wait behind one that is no longer so.
    scaffold.removeCurrentSnackBar();
    scaffold.clearSnackBars();
    // A refusal comes here as the app's own key for it as often as in words.
    final String words = getTranslated(message, scaffold.context) ?? '';
    scaffold.showSnackBar(lavkooMessage(toast: CustomToast(text: words, sanckBarType: kind)));
}


void showCustomToast({bool isSuccess = true, required String message, required BuildContext context}) {
  Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      backgroundColor: isSuccess ? Theme.of(context).colorScheme.onTertiaryContainer : Theme.of(context).colorScheme.error,
      textColor: Theme.of(context).colorScheme.onPrimary,
      fontSize: Dimensions.fontSizeDefault
  );
}