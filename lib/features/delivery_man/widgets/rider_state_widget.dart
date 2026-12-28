import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/helper/rider_words.dart';
import 'package:syriacosmeticsmanger/helper/plain_number.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Whether a delivery man is out there, how customers judged him and how many orders he was given.
class RiderStateWidget extends StatelessWidget {
  const RiderStateWidget({super.key, required this.rider});

  final DeliveryMan rider;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet = LavkooType.note.copyWith(color: palette.mutedText);

    return Wrap(
      spacing: 12,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        LavkooPillWidget(
          text: getTranslated(
              rider.isWorkingNow ? 'online' : 'offline', context)!,
          color: rider.isWorkingNow ? palette.success : palette.mutedText,
        ),
        if (rider.stars case final double stars)
          Row(mainAxisSize: MainAxisSize.min, spacing: 3, children: <Widget>[
            Icon(Icons.star_rounded, size: 17, color: palette.accent),
            Text(plainNumber((stars * 10).round() / 10),
                style: LavkooType.figure(14, weight: 600, color: palette.text)),
          ])
        else
          Text(getTranslated('not_judged_yet', context)!, style: quiet),
        Text(
            getTranslated('orders_given', context)!
                .replaceFirst('{count}', '${rider.ordersGiven}'),
            style: quiet),
      ],
    );
  }
}
