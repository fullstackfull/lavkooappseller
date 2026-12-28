import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/features/media_guidance/media_guidance_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A field of a form under its own name, which stays to be read once the field is filled in.
class LavkooFieldWidget extends StatelessWidget {
  const LavkooFieldWidget({
    super.key,
    required this.name,
    required this.child,
    this.note,
    this.fault,
    this.media,
    this.isRequired = false,
    this.trailing,
    this.fault,
    this.margin = const EdgeInsets.only(bottom: 16),
  });

  /// Already in the words of the reader.
  final String name;
  final Widget child;
  final String? note;

  /// What is wrong with what stands in the field, said in the place of [note] until it is put right.
  final String? fault;

  /// The upload this field takes, by its name in the server's table; what fits it is then written in the place of [note].
  final String? media;
  final bool isRequired;
  final Widget? trailing;

  /// What is wrong with the answer. A field that is typed in says it itself, through its `errorText`.
  final String? fault;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: margin,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4, bottom: 7),
              child: Row(children: <Widget>[
                Expanded(
                  child: Text.rich(
                    TextSpan(text: name, children: <InlineSpan>[
                      if (isRequired)
                        TextSpan(
                            text: '\u00A0*',
                            style: TextStyle(color: palette.warning)),
                    ]),
                    style: LavkooType.label.copyWith(
                        fontSize: 14, color: palette.text),
                  ),
                ),
                if (trailing != null) trailing!,
              ]),
            ),
            child,
            if (fault != null)
              LavkooGrowWidget(child: LavkooFaultWidget(fault!)),
            if (media != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 4, top: 6),
                child: MediaGuidanceWidget(of: media!, otherwise: note),
              )
            else if (fault == null && (note?.isNotEmpty ?? false))
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 4, top: 6),
                child: Text(note!,
                    style: LavkooType.note.copyWith(
                        fontSize: 13, height: 1.5, color: palette.mutedText)),
              ),
          ]),
    );
  }
}

/// What is wrong with an answer that is not typed, right under it.
class LavkooFaultWidget extends StatelessWidget {
  const LavkooFaultWidget(this.words, {super.key});

  final String words;

  @override
  Widget build(BuildContext context) {
    final Color ink = LavkooPalette.of(context).error;

    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 4, top: 7),
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(Icons.error_outline_rounded, size: 17, color: ink),
              const SizedBox(width: 6),
              Expanded(
                child: Text(words,
                    style: LavkooType.small.copyWith(color: ink, height: 1.35)),
              ),
            ]),
      ),
    );
  }
}
