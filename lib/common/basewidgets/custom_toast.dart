import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_toast_widget.dart';

class CustomToast extends StatelessWidget {
  final String text;
  final SnackBarType sanckBarType;

  const CustomToast({super.key, required this.text, required this.sanckBarType});

  @override
  Widget build(BuildContext context) => LavkooToastWidget(
        text: text,
        kind: switch (sanckBarType) {
          SnackBarType.success => LavkooToastKind.done,
          SnackBarType.warning => LavkooToastKind.warning,
          SnackBarType.error => LavkooToastKind.refused,
        },
      );
}
