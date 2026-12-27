import 'dart:math' as math;
import 'dart:ui' show FlutterView;

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'custom_toast.dart';

enum SnackBarType {
  error,
  warning,
  success,
}

double _keyboardOf(BuildContext context) {
  final FlutterView phone = View.of(context);

  return phone.viewInsets.bottom / phone.devicePixelRatio;
}

void showCustomSnackBarWidget(String? message, BuildContext? context, {bool isError = true, bool isToaster = false, SnackBarType? sanckBarType}) {
    final scaffold = ScaffoldMessenger.of(context ?? Get.context!);
    // The last word counts: it does not wait behind one that is no longer so.
    scaffold.removeCurrentSnackBar();
    scaffold.clearSnackBars();
    scaffold.showSnackBar(
      SnackBar(
        elevation: 0.0,
        backgroundColor: Colors.transparent,
        padding: EdgeInsets.zero,
        content: CustomToast(text: message ?? '', sanckBarType: sanckBarType ?? (isError ? SnackBarType.error : SnackBarType.success)),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        // Above the bar at the foot of a page and above the keyboard. The room under the message is no part of it, so the button there can
        // be pressed while the message is read.
        margin: EdgeInsets.fromLTRB(20, 0, 20, math.max(90, _keyboardOf(context ?? Get.context!))),
      ),
    );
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