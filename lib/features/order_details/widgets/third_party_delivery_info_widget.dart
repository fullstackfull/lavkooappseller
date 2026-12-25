import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The company that carries the order, and the number it goes by there.
class ThirdPartyDeliveryInfoWidget extends StatelessWidget {
  final Order? orderModel;
  const ThirdPartyDeliveryInfoWidget({super.key, this.orderModel});

  @override
  Widget build(BuildContext context) {
    return LavkooGroupWidget(
      title: getTranslated('third_party_information', context) ?? '',
      child: Column(children: <Widget>[
        LavkooFactWidget(
            name: getTranslated('third_party_delivery_service', context) ?? '',
            value: orderModel?.thirdPartyServiceName ?? ''),
        LavkooFactWidget(
            name:
                getTranslated('third_party_delivery_tracking_id', context) ?? '',
            value: orderModel?.thirdPartyTrackingId ?? ''),
      ]),
    );
  }
}
