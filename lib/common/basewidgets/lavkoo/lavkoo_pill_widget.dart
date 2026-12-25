import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// A word about the state of a thing, in the colour of that state and always in letters as well.
class LavkooPillWidget extends StatelessWidget {
  const LavkooPillWidget(
      {super.key, required this.text, required this.color, this.about});

  /// The pill of an order's [status].
  factory LavkooPillWidget.ofOrder(BuildContext context,
          {required String? status, required String text}) =>
      LavkooPillWidget(text: text, color: colorOfOrder(context, status));

  static Color colorOfOrder(BuildContext context, String? status) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return switch (status) {
      'pending' => palette.warning,
      'confirmed' || 'delivered' => palette.success,
      'processing' || 'out_for_delivery' => palette.primary,
      'canceled' || 'failed' => palette.error,
      _ => palette.mutedText,
    };
  }

  final String text;

  /// What the word is about, for whoever hears the page instead of seeing where the word stands.
  final String? about;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(LavkooShape.button),
        border: Border.all(color: color.withValues(alpha: .28)),
      ),
      child: Text(text,
          semanticsLabel: about == null ? null : '$about: $text',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: robotoBold.copyWith(fontSize: 12, height: 1.4, color: color)),
    );
  }
}
