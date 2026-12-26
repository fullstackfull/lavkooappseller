import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_contact_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

class CustomerInfoWidget extends StatelessWidget {
  final RefundModel? refundModel;
  const CustomerInfoWidget({super.key, this.refundModel});

  @override
  Widget build(BuildContext context) {
    final customer = refundModel!.customer!;

    return RefundContactWidget(
      title: getTranslated('customer_information', context)!,
      name: '${customer.fName ?? ''} ${customer.lName ?? ''}',
      image: '${customer.imageFullUrl?.path}',
      phone: customer.phone,
      email: customer.email,
      isReachable: customer.id != 0,
    );
  }
}
