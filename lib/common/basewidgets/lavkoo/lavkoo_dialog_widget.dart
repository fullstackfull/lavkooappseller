import 'package:flutter/material.dart';

/// A small page in the middle of the screen, for what has to be answered before anything else. It is as wide as the phone lets it, and
/// what does not fit is reached by scrolling, so that the keyboard never covers an answer.
class LavkooDialogWidget extends StatelessWidget {
  const LavkooDialogWidget(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(20),
      this.width = 420});

  final Widget child;
  final EdgeInsets padding;
  final double width;

  @override
  Widget build(BuildContext context) => Dialog(
        clipBehavior: Clip.antiAlias,
        insetPadding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width),
          child: SingleChildScrollView(padding: padding, child: child),
        ),
      );
}
