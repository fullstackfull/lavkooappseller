import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/helper/rider_words.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/rider_face_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Everybody who delivers for the shop, standing along the road: who works now stands first and in the
/// light, and a touch opens his page.
class DeliveryTeamWidget extends StatelessWidget {
  const DeliveryTeamWidget(
      {super.key,
      required this.riders,
      required this.inAll,
      required this.onOpen,
      required this.onAll});

  /// The first of them, as the server lists them.
  final List<DeliveryMan> riders;
  final int inAll;
  final ValueChanged<DeliveryMan> onOpen;
  final VoidCallback onAll;

  static const double _place = 78;
  static const int _lines = 2;

  bool get _areAllHere => riders.length >= inAll;

  @override
  Widget build(BuildContext context) {
    final List<DeliveryMan> inOrder = <DeliveryMan>[
      ...riders.where((DeliveryMan rider) => rider.isWorkingNow),
      ...riders.where((DeliveryMan rider) => !rider.isWorkingNow),
    ];
    final int working =
        riders.where((DeliveryMan rider) => rider.isWorkingNow).length;

    return LavkooStageWidget(
      margin: EdgeInsets.zero,
      litBy: working,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
      child: Builder(
        builder: (BuildContext context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            LavkooStageNameWidget(
              getTranslated('your_delivery_team', context)!,
              note: getTranslated(
                      _areAllHere ? 'working_now' : 'team_of', context)!
                  .replaceFirst('{count}', '${_areAllHere ? working : inAll}'),
              buttons: 0,
            ),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints room) =>
                  _road(context, inOrder, math.max(1, room.maxWidth ~/ _place)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _road(BuildContext context, List<DeliveryMan> inOrder, int inALine) {
    final int places = inALine * _lines;
    final bool isMore = inAll > places;
    final List<Widget> stands = <Widget>[
      for (final DeliveryMan rider
          in inOrder.take(isMore ? places - 1 : places))
        _Stand(rider: rider, onTap: () => onOpen(rider)),
      if (isMore) _others(context, inAll - places + 1),
    ];

    return Column(
      spacing: 14,
      children: <Widget>[
        for (int at = 0; at < stands.length; at += inALine)
          CustomPaint(
            painter: _Road(LavkooPalette.of(context).strongBorder),
            child: Row(children: <Widget>[
              for (int place = at; place < at + inALine; place++)
                Expanded(
                    child: place < stands.length
                        ? stands[place]
                        : const SizedBox.shrink()),
            ]),
          ),
      ],
    );
  }

  Widget _others(BuildContext context, int count) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPressWidget(
      onTap: onAll,
      label: getTranslated('delivery_man_list', context),
      child: Column(children: <Widget>[
        Container(
          width: 60,
          height: 60,
          alignment: Alignment.center,
          decoration:
              BoxDecoration(shape: BoxShape.circle, color: palette.strongFill),
          child: Text('+$count',
              textDirection: TextDirection.ltr,
              style: LavkooType.figure(17, weight: 500, color: palette.text)),
        ),
        const SizedBox(height: 6),
        Text(getTranslated('all', context)!,
            style: LavkooType.small.copyWith(color: palette.secondText)),
      ]),
    );
  }
}

class _Stand extends StatelessWidget {
  const _Stand({required this.rider, required this.onTap});

  final DeliveryMan rider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPressWidget(
      onTap: onTap,
      label: rider.fullName,
      child: Column(children: <Widget>[
        RiderFaceWidget(
            name: rider.fullName,
            address: rider.imageFullUrl?.path,
            isWorking: rider.isWorkingNow),
        const SizedBox(height: 6),
        Text(rider.fName ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: LavkooType.small.copyWith(
                color: rider.isWorkingNow ? palette.text : palette.mutedText)),
      ]),
    );
  }
}

/// The dashes of the road behind those who stand on it.
class _Road extends CustomPainter {
  const _Road(this.colour);

  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint dash = Paint()
      ..color = colour
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (double x = 2; x < size.width; x += 13) {
      canvas.drawLine(
          Offset(x, 30), Offset(math.min(x + 6, size.width), 30), dash);
    }
  }

  @override
  bool shouldRepaint(_Road old) => old.colour != colour;
}
