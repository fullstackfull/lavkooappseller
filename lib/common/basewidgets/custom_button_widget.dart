import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

class CustomButtonWidget extends StatelessWidget {
  final Function? onTap;
  final String? btnTxt;
  final bool isColor;
  final Color? backgroundColor;
  final Color? fontColor;
  final Color? borderColor;
  final double? buttonHeight;
  final double? textSize;
  final bool isLoading;
  final TextStyle? textStyle;

  const CustomButtonWidget({
    super.key, this.onTap,
    required this.btnTxt,
    this.backgroundColor,
    this.isColor = false,
    this.fontColor,
    this.borderColor,
    this.buttonHeight = LavkooShape.touch,
    this.textSize = Dimensions.fontSizeDefault,
    this.isLoading = false, this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    if (isLoading) {
      return Center(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        SizedBox(height: 15, width: 15,
          child: CircularProgressIndicator(color: palette.primary, strokeWidth: 2),
        ),
        const SizedBox(width: Dimensions.paddingSizeSmall),

        Text(getTranslated('loading', context)!, style: robotoBold.copyWith(color: palette.primary)),
      ]));
    }

    // The quiet button of a pair, and one that cannot be pressed yet, are asked for in the colour of quiet words.
    final Color fill = backgroundColor == palette.mutedText ? palette.surfaceAlt : backgroundColor ?? palette.primary;

    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap as void Function()?,
        child: Container(
          width: double.infinity,
          height: buttonHeight, alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(LavkooShape.button),
            border: borderColor == null ? null : Border.all(color: borderColor!),
          ),
          child: Text(btnTxt!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textStyle ?? robotoBold.copyWith(fontSize: textSize, color: fontColor ?? palette.wordsOn(fill)),
          ),
        ),
      ),
    );
  }
}
