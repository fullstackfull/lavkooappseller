import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_question_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

class CustomConfirmationDialogWidget extends StatelessWidget {
  final String? icon;
  final String title;
  final String description;
  final List<String>? highlightTexts;
  final String? yesButtonText;
  final String? noButtonText;
  final VoidCallback onYesPressed;
  final VoidCallback? onNoPressed;
  final bool isLoading;

  const CustomConfirmationDialogWidget({
    super.key,
    this.icon,
    required this.title,
    required this.description,
    this.highlightTexts,
    this.yesButtonText,
    this.noButtonText,
    required this.onYesPressed,
    this.onNoPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return LavkooQuestionWidget(
      title: title,
      yes: yesButtonText ?? getTranslated('yes', context)!,
      no: noButtonText ?? getTranslated('no', context)!,
      isBusy: isLoading,
      onYes: onYesPressed,
      onNo: onNoPressed,
      child: RichDescriptionWidget(description: description, highlightTexts: highlightTexts),
    );
  }
}

class RichDescriptionWidget extends StatelessWidget {
  final String description;
  final List<String>? highlightTexts;
  final TextAlign textAlign;

  const RichDescriptionWidget({
    super.key,
    required this.description,
    this.highlightTexts,
    this.textAlign = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    if (highlightTexts == null || highlightTexts!.isEmpty) {
      return Text(
        description,
        textAlign: textAlign,
        style: TextStyle(
          fontSize: Dimensions.fontSizeDefault,
          height: 1.4,
          color: Theme.of(context).hintColor,
        ),
      );
    }

    List<TextSpan> spans = [];
    String remainingText = description;

    while (remainingText.isNotEmpty) {
      int firstIndex = -1;
      String currentHighlight = "";

      for (String highlight in highlightTexts!) {
        int index = remainingText.indexOf(highlight);
        if (index != -1 && (firstIndex == -1 || index < firstIndex)) {
          firstIndex = index;
          currentHighlight = highlight;
        }
      }

      if (firstIndex != -1) {
        if (firstIndex > 0) {
          spans.add(TextSpan(text: remainingText.substring(0, firstIndex)));
        }

        spans.add(TextSpan(
          text: currentHighlight,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.headlineMedium?.color ?? Colors.black,
          ),
        ));
        remainingText = remainingText.substring(firstIndex + currentHighlight.length);
      } else {
        spans.add(TextSpan(text: remainingText));
        remainingText = "";
      }
    }

    return RichText(
      textAlign: textAlign,
      text: TextSpan(
        style: TextStyle(
          fontSize: Dimensions.fontSizeDefault,
          height: 1.4,
          fontFamily: LavkooType.family,
          fontFamilyFallback: LavkooType.fallback,
          color: Theme.of(context).hintColor,
        ),
        children: spans,
      ),
    );
  }
}