import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// One thing an act changes: its name, what it is now, and what it becomes.
class PlatformChange {
  final String name;
  final String before;
  final String after;

  /// Whether the two are figures or codes, which are written left to right on every page.
  final bool isFigure;

  const PlatformChange(
      {required this.name,
      required this.before,
      required this.after,
      this.isFigure = true});

  /// Only the ones that change anything.
  static List<PlatformChange> among(List<PlatformChange> all) => all
      .where((PlatformChange change) => change.before != change.after)
      .toList();
}

/// What an act changes, line by line: what it is now, an arrow the way the page is read, and what it becomes.
class PlatformChangesWidget extends StatelessWidget {
  final List<PlatformChange> changes;

  const PlatformChangesWidget({super.key, required this.changes});

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        for (final PlatformChange change in changes) _line(context, change),
      ]);

  Widget _line(BuildContext context, PlatformChange change) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      container: true,
      label:
          '${change.name}: ${getTranslated('platform_admin_now', context)} ${change.before}, ${getTranslated('platform_admin_becomes', context)} ${change.after}',
      child: ExcludeSemantics(
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(LavkooShape.input),
            border: Border.all(color: palette.border),
          ),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(change.name,
                    style: robotoRegular.copyWith(
                        fontSize: 12.5, color: palette.mutedText)),
                const SizedBox(height: 4),
                Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      _value(change, change.before,
                          robotoRegular.copyWith(color: palette.mutedText)),
                      Icon(Icons.arrow_forward_rounded,
                          size: 18, color: palette.mutedText),
                      _value(change, change.after,
                          robotoBold.copyWith(color: palette.text)),
                    ]),
              ]),
        ),
      ),
    );
  }

  static Widget _value(PlatformChange change, String value, TextStyle style) =>
      Text(value.isEmpty ? '–' : value,
          textDirection: change.isFigure ? TextDirection.ltr : null,
          style: style.copyWith(fontSize: 15.5));
}
