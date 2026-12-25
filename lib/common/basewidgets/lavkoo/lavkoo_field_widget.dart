import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// A field of a form under its own name, which stays to be read once the field is filled in.
class LavkooFieldWidget extends StatelessWidget {
  const LavkooFieldWidget({
    super.key,
    required this.name,
    required this.child,
    this.note,
    this.isRequired = false,
    this.trailing,
    this.margin = const EdgeInsets.only(bottom: 16),
  });

  /// Already in the words of the reader.
  final String name;
  final Widget child;
  final String? note;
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
                            text: ' *', style: TextStyle(color: palette.error)),
                    ]),
                    style: robotoMedium.copyWith(
                        fontSize: 13.5, color: palette.text),
                  ),
                ),
                if (trailing != null) trailing!,
              ]),
            ),
            child,
            if (note?.isNotEmpty ?? false)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 4, top: 6),
                child: Text(note!,
                    style: robotoRegular.copyWith(
                        fontSize: 12.5, height: 1.5, color: palette.mutedText)),
              ),
          ]),
    );
  }
}
