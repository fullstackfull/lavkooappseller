import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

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
    // The quiet button of a pair, and one that cannot be pressed yet, are asked for in the colour of quiet words.
    final bool isQuiet = backgroundColor == palette.mutedText;
    final Color? fill = isQuiet ? palette.strongFill : backgroundColor == palette.primary ? null : backgroundColor;
    final Color? ink = fontColor ?? (fill == null ? null : isQuiet ? palette.text : palette.wordsOn(fill));

    return SizedBox(
      width: double.infinity,
      height: buttonHeight,
      child: FilledButton(
        onPressed: isLoading || onTap == null ? null : () {
          LavkooHaptics.light();
          onTap!();
        },
        style: FilledButton.styleFrom(
          minimumSize: Size.zero,
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
          backgroundColor: fill,
          foregroundColor: ink,
          side: borderColor == null ? null : BorderSide(color: borderColor!),
        ),
        child: isLoading ? const _Working() : Text(btnTxt!,
          maxLines: 2,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: (textStyle ?? TextStyle(fontSize: textSize)).copyWith(height: 1.15),
        ),
      ),
    );
  }
}

class _Working extends StatelessWidget {
  const _Working();

  @override
  Widget build(BuildContext context) => Row(mainAxisAlignment: MainAxisAlignment.center, children: [
    const LavkooBusyMarkWidget(size: 16),
    const SizedBox(width: Dimensions.paddingSizeSmall),
    Text(getTranslated('loading', context)!),
  ]);
}
