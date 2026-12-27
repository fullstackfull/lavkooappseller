import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/theme/app_glass.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

class CustomToast extends StatelessWidget {
  final String text;
  final SnackBarType sanckBarType;

  const CustomToast({super.key, required this.text, required this.sanckBarType});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final (IconData icon, Color tone) = switch (sanckBarType) {
      SnackBarType.success => (Icons.check_circle_rounded, palette.success),
      SnackBarType.warning => (Icons.error_rounded, palette.warning),
      SnackBarType.error => (Icons.cancel_rounded, palette.error),
    };

    return Material(
      color: Colors.transparent,
      child: Padding(
        // Above the bar at the foot of a page, and above the keyboard.
        padding: EdgeInsets.only(bottom: math.max(90, MediaQuery.viewInsetsOf(context).bottom)),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(LavkooShape.card),
              border: Border.all(color: palette.border),
              boxShadow: AppGlass.of(context).shadowMedium,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            margin: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 20, color: tone),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              Flexible(child: Text(text, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: palette.text), maxLines: 3)),
            ]),
          ),
        ),
      ),
    );
  }
}
