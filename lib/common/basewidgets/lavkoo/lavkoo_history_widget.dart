import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_wayside_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How something that is written down stands to the others.
enum LavkooHappened {
  /// It has happened.
  once,

  /// It is what holds now.
  last,

  /// It was cancelled, sent back, refused.
  wrong,

  /// It has not happened yet and will, if all goes on as it does.
  ahead,
}

/// Something that happened to an order, a refund, a delivery man, a request.
@immutable
class LavkooHappening {
  const LavkooHappening({
    required this.name,
    this.when,
    this.note,
    this.icon = Icons.check_rounded,
    this.happened = LavkooHappened.once,
  });

  final String name;

  /// As it is said on the page: "Today, 10:48".
  final String? when;

  /// Who did it and why, as it was written.
  final String? note;
  final IconData icon;
  final LavkooHappened happened;
}

/// What happened, in the order it is given in, beside a road that runs down the page. Only what the server
/// has written down: nothing is concluded from where things stand now.
class LavkooHistoryWidget extends StatelessWidget {
  const LavkooHistoryWidget({super.key, required this.happenings});

  final List<LavkooHappening> happenings;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final (int index, LavkooHappening happening)
              in happenings.indexed)
            LavkooWaysideWidget(
              mark: _Mark(happening),
              on: index == happenings.length - 1
                  ? LavkooRoadOn.ends
                  : happenings[index + 1].happened == LavkooHappened.ahead
                      ? LavkooRoadOn.ahead
                      : LavkooRoadOn.travelled,
              child: _Said(happening),
            ),
        ],
      );
}

class _Said extends StatelessWidget {
  const _Said(this.happening);

  final LavkooHappening happening;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(happening.name,
              style: LavkooType.label.copyWith(
                  height: 1.4,
                  color: switch (happening.happened) {
                    LavkooHappened.wrong => palette.error,
                    LavkooHappened.ahead => palette.mutedText,
                    _ => palette.text,
                  })),
          if (happening.when != null)
            Text(happening.when!,
                style: LavkooType.note
                    .copyWith(height: 1.4, color: palette.mutedText)),
          if (happening.note?.isNotEmpty ?? false)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(happening.note!,
                  style: LavkooType.note
                      .copyWith(height: 1.45, color: palette.secondText)),
            ),
        ],
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark(this.happening);

  final LavkooHappening happening;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final LavkooLight light = LavkooLight.of(context);
    final LavkooHappened happened = happening.happened;
    final bool isLit = happened == LavkooHappened.last;

    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: isLit ? light.lampGradient : null,
        boxShadow: isLit ? light.lampShadow : null,
        color: isLit
            ? null
            : switch (happened) {
                LavkooHappened.wrong => palette.errorSoft,
                LavkooHappened.ahead => palette.fill,
                _ => palette.accent.withValues(alpha: .13),
              },
        border: isLit
            ? null
            : Border.all(
                color: switch (happened) {
                LavkooHappened.wrong => palette.errorMark,
                LavkooHappened.ahead => palette.strongBorder,
                _ => palette.accent,
              }),
      ),
      child: Icon(happening.icon,
          size: 16,
          color: isLit
              ? light.onLamp
              : switch (happened) {
                  LavkooHappened.wrong => palette.error,
                  LavkooHappened.ahead => palette.mutedText,
                  _ => palette.warning,
                }),
    );
  }
}
