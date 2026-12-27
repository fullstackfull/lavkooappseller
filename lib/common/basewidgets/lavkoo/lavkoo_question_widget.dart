import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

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
      insetPadding: const EdgeInsets.all(20),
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
                        style:
                            LavkooType.words(20, FontWeight.w800, palette.text)
                                .copyWith(height: 1.35)),
                  ),
                  const SizedBox(height: 8),
                ],
                DefaultTextStyle.merge(
                  style: LavkooType.words(14.5, FontWeight.w500,
                          title == null ? palette.text : palette.secondText)
                      .copyWith(height: 1.6),
                  child: child,
                ),
                const SizedBox(height: 24),
                Row(children: <Widget>[
                  Expanded(
                    child: CustomButtonWidget(
                      btnTxt: no ?? getTranslated('no', context),
                      backgroundColor: palette.mutedText,
                      onTap:
                          isBusy ? null : onNo ?? () => Navigator.pop(context),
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
