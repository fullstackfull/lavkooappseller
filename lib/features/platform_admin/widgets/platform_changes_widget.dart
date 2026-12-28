import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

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

/// What an act changes, one after the other: what it is now stands in the shade, and an arrow leads to what it becomes, in the
/// light.
class PlatformChangesWidget extends StatelessWidget {
  const PlatformChangesWidget({super.key, required this.changes});

  final List<PlatformChange> changes;

  @override
  Widget build(BuildContext context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: <Widget>[
            for (final PlatformChange change in changes) _Change(change),
          ]);
}

class _Change extends StatelessWidget {
  const _Change(this.change);

  final PlatformChange change;

  /// Two places beside each other need so much room in letters of the usual size.
  static const double _roomForTwo = 230;

  @override
  Widget build(BuildContext context) {
    final String now = getTranslated('platform_admin_now', context)!;
    final String becomes = getTranslated('platform_admin_becomes', context)!;
    final Widget before = _Place(
        words: now, value: change.before, isFigure: change.isFigure);
    final Widget after = _Place(
        words: becomes,
        value: change.after,
        isFigure: change.isFigure,
        isLit: true);

    return Semantics(
      container: true,
      label:
          '${change.name}: $now ${change.before}, $becomes ${change.after}',
      child: ExcludeSemantics(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(change.name,
                  style: LavkooType.small.copyWith(
                      height: 1.4, color: LavkooPalette.of(context).mutedText)),
              const SizedBox(height: 6),
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints room) =>
                    room.maxWidth <
                            MediaQuery.textScalerOf(context).scale(_roomForTwo)
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                                before,
                                const _Arrow(icon: Icons.arrow_downward_rounded),
                                after
                              ])
                        : IntrinsicHeight(
                            child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  Expanded(child: before),
                                  const _Arrow(icon: Icons.arrow_forward_rounded),
                                  Expanded(child: after),
                                ]),
                          ),
              ),
            ]),
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 18, color: LavkooPalette.of(context).accent),
      );
}

class _Place extends StatelessWidget {
  const _Place(
      {required this.words,
      required this.value,
      required this.isFigure,
      this.isLit = false});

  final String words;
  final String value;
  final bool isFigure;
  final bool isLit;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LavkooLight light = LavkooLight.of(context);
    final Color ink = isLit ? light.onLamp : palette.secondText;

    return Container(
      padding: const EdgeInsets.fromLTRB(13, 9, 13, 11),
      decoration: BoxDecoration(
        color: isLit ? null : palette.fill,
        gradient: isLit ? light.lampGradient : null,
        borderRadius: BorderRadius.circular(LavkooShape.input),
        border: Border.all(color: isLit ? light.lampEdge : palette.border),
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(words,
                style: LavkooType.axis
                    .copyWith(color: ink.withValues(alpha: .8))),
            const SizedBox(height: 2),
            Text(value.isEmpty ? '–' : value,
                textDirection: isFigure ? TextDirection.ltr : null,
                style: LavkooType.words(isLit ? 17 : 15.5,
                        isLit ? FontWeight.w800 : FontWeight.w600, ink)
                    .copyWith(height: 1.4)),
          ]),
    );
  }
}
