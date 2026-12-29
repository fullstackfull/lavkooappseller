import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stars_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/helper/rider_words.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_details_screen.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A delivery man under the podium: his place, his face, his stars and how many orders he delivered.
class TopDeliveryManWidget extends StatelessWidget {
  const TopDeliveryManWidget(
      {super.key, this.deliveryMan, required this.place});

  final DeliveryMan? deliveryMan;

  /// His place among the best, from one.
  final int place;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final DeliveryMan rider = deliveryMan!;

    return LavkooPressWidget(
      onTap: () => openRider(context, rider),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(children: <Widget>[
          SizedBox(
            width: 30,
            child: Text('$place',
                textAlign: TextAlign.center,
                style: LavkooType.figure(20,
                    weight: 300, color: palette.mutedText)),
          ),
          const SizedBox(width: 10),
          LavkooFaceWidget(
              name: rider.fullName,
              address: rider.imageFullUrl?.path,
              size: 46),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: <Widget>[
                LavkooNameText(rider.fullName,
                    maxLines: 2,
                    style: LavkooType.label
                        .copyWith(fontSize: 15.5, color: palette.text)),
                if (rider.stars case final double stars)
                  LavkooStarsWidget(rating: stars, size: 15),
              ],
            ),
          ),
          const SizedBox(width: 12),
          LavkooFigureText('${rider.deliveredOrderCount ?? 0}', size: 21),
        ]),
      ),
    );
  }
}

void openRider(BuildContext context, DeliveryMan rider) => Navigator.push(
    context,
    MaterialPageRoute<void>(
        builder: (_) => DeliveryManDetailsScreen(deliveryMan: rider)));
