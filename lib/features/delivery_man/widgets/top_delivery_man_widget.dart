import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_details_screen.dart';

/// A courier of the shop as one line of a list: how they are rated and how many orders they delivered.
class TopDeliveryManWidget extends StatelessWidget {
  final DeliveryMan? deliveryMan;
  const TopDeliveryManWidget({super.key, this.deliveryMan});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final double rating = (deliveryMan?.rating?.isNotEmpty ?? false)
        ? double.parse('${deliveryMan?.rating?[0].average}')
        : 0;

    return LavkooCardWidget(
      corner: LavkooShape.inner,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => DeliveryManDetailsScreen(deliveryMan: deliveryMan))),
      child: Row(children: <Widget>[
        ClipOval(
          child: ColoredBox(
            color: palette.surfaceAlt,
            child: CustomImageWidget(
                image: '${deliveryMan!.imageFullUrl?.path}',
                width: 52,
                height: 52),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('${deliveryMan!.fName!} ${deliveryMan!.lName!}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: robotoMedium.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                        color: palette.text)),
                if (rating > 0)
                  Row(children: <Widget>[
                    Icon(Icons.star_rounded,
                        size: 16,
                        color: palette.accent,
                        semanticLabel: getTranslated('rating', context)),
                    const SizedBox(width: 4),
                    Text(rating.toStringAsFixed(1),
                        style: robotoMedium.copyWith(
                            fontSize: Dimensions.fontSizeSmall,
                            color: palette.text)),
                  ]),
              ]),
        ),
        const SizedBox(width: 10),
        Column(children: <Widget>[
          Text(
              NumberFormat.compact()
                  .format(deliveryMan?.deliveredOrderCount ?? 0),
              style: robotoBold.copyWith(fontSize: 18, color: palette.text)),
          Text(getTranslated('order_deliver', context) ?? '',
              style: robotoRegular.copyWith(
                  fontSize: Dimensions.fontSizeSmall,
                  color: palette.mutedText)),
        ]),
      ]),
    );
  }
}
