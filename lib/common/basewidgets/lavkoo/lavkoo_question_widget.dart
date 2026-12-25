import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// A question before something is done: what is asked, what it means, and the two answers.
class LavkooQuestionWidget extends StatelessWidget {
  const LavkooQuestionWidget({
    super.key,
    this.title,
    required this.child,
    required this.onYes,
    this.onNo,
    this.yes,
    this.no,
    this.color,
    this.isBusy = false,
  });

  final String? title;
  final Widget child;
  final VoidCallback onYes;
  final VoidCallback? onNo;
  final String? yes;
  final String? no;

  /// Of the answer that goes ahead; the colour of a warning for what cannot be taken back.
  final Color? color;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Dialog(
      backgroundColor: palette.surface,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LavkooShape.card)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (title != null) ...<Widget>[
                  Semantics(
                    header: true,
                    child: Text(title!,
                        style: robotoBold.copyWith(
                            fontSize: 18, height: 1.35, color: palette.text)),
                  ),
                  const SizedBox(height: 8),
                ],
                DefaultTextStyle.merge(
                  style: robotoRegular.copyWith(
                      fontSize: 14.5,
                      height: 1.6,
                      color: title == null ? palette.text : palette.mutedText),
                  child: child,
                ),
                const SizedBox(height: 24),
                Row(children: <Widget>[
                  Expanded(
                    child: CustomButtonWidget(
                      btnTxt: no ?? getTranslated('no', context),
                      backgroundColor: palette.mutedText,
                      onTap: isBusy
                          ? null
                          : onNo ?? () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: isBusy
                        ? const Center(
                            child: SizedBox.square(
                                dimension: 24,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2)))
                        : CustomButtonWidget(
                            btnTxt: yes ?? getTranslated('yes', context),
                            backgroundColor: color,
                            onTap: onYes,
                          ),
                  ),
                ]),
              ]),
        ),
      ),
    );
  }
}
