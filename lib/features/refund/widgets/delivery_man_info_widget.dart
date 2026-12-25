import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/refund/controllers/refund_controller.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_contact_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class DeliveryManInfoWidget extends StatelessWidget {
  final RefundController? refundReq;
  const DeliveryManInfoWidget({super.key, this.refundReq});

  @override
  Widget build(BuildContext context) {
    final deliveryMan = refundReq!.refundDetailsModel!.deliverymanDetails!;

    return RefundContactWidget(
      title: getTranslated('deliveryman_contact_details', context)!,
      name: '${deliveryMan.fName ?? ''} ${deliveryMan.lName ?? ''}',
      image: '${Provider.of<SplashController>(context, listen: false).baseUrls!.deliveryManImageUrl}/${deliveryMan.image}',
      phone: deliveryMan.phone,
      email: deliveryMan.email,
    );
  }
}
