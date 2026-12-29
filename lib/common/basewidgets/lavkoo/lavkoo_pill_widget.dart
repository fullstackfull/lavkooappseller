import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_state_mark.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A word about the state of a thing, in the colour of that state and always in letters as well.
class LavkooPillWidget extends StatelessWidget {
  const LavkooPillWidget(
      {super.key,
      required this.text,
      required this.color,
      this.about,
      this.state});

  /// The pill of an order's [status], with the mark that status has everywhere.
  factory LavkooPillWidget.ofOrder(BuildContext context,
          {required String? status, required String text}) =>
      LavkooPillWidget(
          text: text,
          color: colorOfOrder(context, status),
          state: LavkooState.ofOrder(status));

  static Color colorOfOrder(BuildContext context, String? status) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return switch (status) {
      'pending' || 'confirmed' => palette.warning,
      'processing' || 'out_for_delivery' || 'delivered' => palette.success,
      'canceled' || 'failed' || 'returned' => palette.error,
      _ => palette.mutedText,
    };
  }

  final String text;

  /// What the word is about, for whoever hears the page instead of seeing where the word stands.
  final String? about;
  final Color color;

  /// Where the word is the state of an order.
  final LavkooState? state;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
          color: color.withValues(alpha: .13),
          borderRadius: BorderRadius.circular(LavkooShape.button)),
      child: Padding(
        padding:
            EdgeInsetsDirectional.fromSTEB(state == null ? 11 : 6, 5, 11, 5),
        child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
          if (state != null) ...<Widget>[
            LavkooStateMark(state!, size: 15),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(text,
                semanticsLabel: about == null ? null : '$about: $text',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: LavkooType.small.copyWith(height: 1.3, color: color)),
          ),
        ]),
      ),
    );
  }
}
