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
              LavkooGrowWidget(child: _fault(palette))
            else if (media != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 4, top: 6),
                child: MediaGuidanceWidget(of: media!, otherwise: note),
              )
            else if (note?.isNotEmpty ?? false)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 4, top: 6),
                child: Text(note!,
                    style: LavkooType.note.copyWith(
                        fontSize: 13, height: 1.5, color: palette.mutedText)),
              ),
          ]),
    );
  }

  Widget _fault(LavkooPalette palette) => Semantics(
        liveRegion: true,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, top: 6),
          child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(Icons.error_outline_rounded,
                      size: 16, color: palette.error),
                ),
                Expanded(
                  child: Text(fault!,
                      style: LavkooType.note.copyWith(
                          fontSize: 13, height: 1.5, color: palette.error)),
                ),
              ]),
        ),
      );
}
