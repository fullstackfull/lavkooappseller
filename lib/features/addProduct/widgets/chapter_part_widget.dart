import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One part of a chapter under its name, with room for the helper's pen beside the name.
class ChapterPartWidget extends StatelessWidget {
  const ChapterPartWidget({
    super.key,
    required this.title,
    required this.children,
    this.note,
    this.pen,
  });

  /// Already in the words of the reader, as is [note].
  final String title;
  final String? note;

  /// Lays the pen beside the name.
  final Widget Function(Widget name)? pen;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 30, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            pen?.call(_name(context)) ?? _name(context),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      );

  Widget _name(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(title,
                style: LavkooType.words(19, FontWeight.w800, palette.text)),
          ),
          if (note != null)
            Text(note!,
                style: LavkooType.note
                    .copyWith(height: 1.45, color: palette.mutedText)),
        ],
      ),
    );
  }
}
