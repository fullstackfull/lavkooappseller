import 'package:flutter/material.dart';

/// Goes back from a page. One that a notice opened by starting the app has nothing under it, and goes to [home].
void leavePage(BuildContext context, {required Widget home}) {
  final NavigatorState navigator = Navigator.of(context);
  if (navigator.canPop()) {
    navigator.pop();
  } else {
    navigator.pushReplacement(MaterialPageRoute<void>(builder: (_) => home));
  }
}
