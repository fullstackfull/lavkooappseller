import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grown.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/models/chat_person.dart';
import 'package:syriacosmeticsmanger/features/chat/widgets/unread_mark_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Who wrote and was not read yet: their faces, each in a ring of light that closes when the page opens.
class UnreadVoicesWidget extends StatelessWidget {
  const UnreadVoicesWidget(
      {super.key, required this.voices, required this.onOpen});

  final List<(ChatPerson person, int unread)> voices;

  /// Called with the place of the face in [voices].
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(getTranslated('not_read_yet', context)!,
              style: LavkooType.title.copyWith(color: palette.text)),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: <Widget>[
                  for (final (int at, (ChatPerson, int) voice)
                      in voices.indexed)
                    _Voice(
                      person: voice.$1,
                      unread: voice.$2,
                      place: at,
                      onTap: () => onOpen(at),
                    ),
                ]),
          ),
        ]);
  }
}

class _Voice extends StatelessWidget {
  const _Voice({
    required this.person,
    required this.unread,
    required this.place,
    required this.onTap,
  });

  final ChatPerson person;
  final int unread;
  final int place;
  final VoidCallback onTap;

  static const double _face = 60;
  static const double _ring = 74;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPressWidget(
      onTap: onTap,
      child: SizedBox(
        width: 84,
        child: Column(children: <Widget>[
          Stack(children: <Widget>[
            LavkooGrown(
              data: unread,
              painted: (LavkooGrowth growth) => _ClosingRing(
                  growth: growth, place: place, color: palette.accent),
              child: SizedBox.square(
                dimension: _ring,
                child: Center(
                    child: LavkooFaceWidget(
                        name: person.name,
                        address: person.address,
                        size: _face)),
              ),
            ),
            PositionedDirectional(
                top: 0, end: 0, child: UnreadMarkWidget(count: unread)),
          ]),
          const SizedBox(height: 6),
          Text(person.firstName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: LavkooType.small.copyWith(color: palette.text)),
        ]),
      ),
    );
  }
}

/// Runs once round the face, one face after the other.
class _ClosingRing extends CustomPainter {
  _ClosingRing({required this.growth, required this.place, required this.color})
      : super(repaint: growth.way);

  final LavkooGrowth growth;
  final int place;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawArc(
        (Offset.zero & size).deflate(2),
        -math.pi / 2,
        2 * math.pi * growth.of(place * 2),
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 2.5
          ..color = color,
      );

  @override
  bool shouldRepaint(_ClosingRing old) =>
      old.color != color || old.place != place;
}
