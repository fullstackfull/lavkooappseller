import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The courier who carries the order, and how to reach them.
class DeliveryManContactInformationWidget extends StatelessWidget {
  final String? orderType;
  final Order? orderModel;
  final bool? onlyDigital;
  const DeliveryManContactInformationWidget(
      {super.key, this.orderModel, this.orderType, this.onlyDigital});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet =
        robotoRegular.copyWith(fontSize: 13.5, color: palette.mutedText);
    final courier = orderModel!.deliveryMan!;

    return LavkooGroupWidget(
      title: getTranslated('deliveryman_information', context) ?? '',
      child: Row(children: <Widget>[
        ClipOval(
          child: CustomImageWidget(
              height: 48,
              width: 48,
              fit: BoxFit.cover,
              image: '${courier.imageFullUrl?.path}'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('${courier.fName ?? ''} ${courier.lName ?? ''}'.trim(),
                    style: robotoBold.copyWith(
                        fontSize: 15, color: palette.text)),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: SelectableText(
                      '${courier.countryCode ?? ''} ${courier.phone ?? ''}'
                          .trim(),
                      style: quiet),
                ),
                if ((courier.email ?? '').isNotEmpty)
                  SelectableText(courier.email!, style: quiet),
              ]),
        ),
      ]),
    );
  }
}
