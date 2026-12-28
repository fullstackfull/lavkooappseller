import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/helper/refused_for_good.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Stands where a page waits for its answer: [waiting] until it comes, and once it could not be read, why
/// and a way to ask again. Somebody who has no right to it is told so, and is offered no second try that brings the same.
class LavkooUnreadWidget extends StatelessWidget {
  const LavkooUnreadWidget({
    super.key,
    required this.why,
    required this.again,
    this.waiting = const SizedBox.shrink(),
  }) : isOnePartOfMany = false;

  /// Where the rest of the page was read: one line instead of a drawing.
  const LavkooUnreadWidget.line({
    super.key,
    required this.why,
    required this.again,
    this.waiting = const SizedBox.shrink(),
  }) : isOnePartOfMany = true;

  final String? why;
  final VoidCallback again;
  final Widget waiting;
  final bool isOnePartOfMany;

  @override
  Widget build(BuildContext context) {
    final String? why = this.why;
    if (why == null) return waiting;
    final bool isForGood = RefusedForGood.isSaidIn(why, context);
    if (isOnePartOfMany) {
      return _Line(why: why, again: isForGood ? null : again);
    }

    return LavkooEmptyWidget(
      scene: isForGood ? LavkooScene.lock : LavkooScene.candleOut,
      title: why,
      note: isForGood
          ? getTranslated('the_owner_can_change_this', context)
          : null,
      action: isForGood
          ? null
          : OutlinedButton(
              onPressed: again, child: Text(getTranslated('retry', context)!)),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.why, required this.again});

  final String why;
  final VoidCallback? again;

  @override
  Widget build(BuildContext context) => Row(spacing: 14, children: <Widget>[
        Expanded(
          child: Text(why,
              style: LavkooType.note.copyWith(
                  height: 1.5, color: LavkooPalette.of(context).secondText)),
        ),
        if (again case final VoidCallback again)
          LavkooRoundButtonWidget(
              icon: Icons.refresh_rounded,
              label: getTranslated('retry', context)!,
              size: LavkooShape.touch,
              onTap: again)
        else
          Icon(Icons.lock_outline_rounded,
              color: LavkooPalette.of(context).mutedText),
      ]);
}
