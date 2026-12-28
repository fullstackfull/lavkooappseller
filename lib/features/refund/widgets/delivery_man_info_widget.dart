import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_details_model.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_contact_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Who carried the goods that are sent back.
class DeliveryManInfoWidget extends StatelessWidget {
  const DeliveryManInfoWidget({super.key, required this.courier});

  final DeliverymanDetails courier;

  @override
  Widget build(BuildContext context) {
    final String folder =
        '${context.read<SplashController>().baseUrls?.deliveryManImageUrl}';

    return LavkooGroupWidget(
      title: getTranslated('deliveryman_contact_details', context)!,
      margin: const EdgeInsets.only(top: 14),
      child: RefundContactWidget(
        name: '${courier.fName ?? ''} ${courier.lName ?? ''}'.trim(),
        image: courier.image == null ? null : '$folder/${courier.image}',
        phone: courier.phone,
        email: courier.email,
      ),
    );
  }
}
