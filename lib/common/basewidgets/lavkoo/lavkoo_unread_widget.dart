import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Stands where a page waits for its answer: [waiting] until it comes, and once it could not be read, why and a way to ask again.
class LavkooUnreadWidget extends StatelessWidget {
  const LavkooUnreadWidget(
      {super.key,
      required this.why,
      required this.again,
      this.waiting = const SizedBox.shrink()});

  final String? why;
  final VoidCallback again;
  final Widget waiting;

  @override
  Widget build(BuildContext context) => why == null
      ? waiting
      : LavkooEmptyWidget(
          scene: LavkooScene.candleOut,
          title: why!,
          action: OutlinedButton(
              onPressed: again, child: Text(getTranslated('retry', context)!)),
        );
}
