import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order/widgets/reach_customer_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/change_amount_widget.dart';
import 'package:syriacosmeticsmanger/helper/copy_number.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/open_outside.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Who carries the order: the shop's own courier with a face and a number to call, or a company with the
/// number the parcel is followed by.
class CourierCardWidget extends StatelessWidget {
  const CourierCardWidget({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final bool isOwn = order.deliveryMan != null;
    if (!isOwn && order.thirdPartyServiceName == null) {
      return const SizedBox.shrink();
    }
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? expected = order.expectedDeliveryDate;

    return LavkooGroupWidget(
      title: getTranslated(
          isOwn ? 'deliveryman_information' : 'third_party_information',
          context)!,
      trailing: expected == null
          ? null
          : Text(
              '${getTranslated('expected_delivery_date', context)} '
              '${DayNames.day(context, expected)}',
              style: LavkooType.note.copyWith(color: palette.mutedText)),
      child: Column(children: <Widget>[
        isOwn ? _OwnCourier(order: order) : _Company(order: order),
        if (isOwn)
          ChangeAmountWidget(
            amount: order.bringCashAmount ?? 0,
            currency: order.bringChangeAmountCurrency ?? '',
          ),
      ]),
    );
  }
}

class _OwnCourier extends StatelessWidget {
  const _OwnCourier({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final DeliveryMan courier = order.deliveryMan!;
    final String name = '${courier.fName ?? ''} ${courier.lName ?? ''}'.trim();
    final String phone = '${courier.countryCode ?? ''}${courier.phone ?? ''}';
    final String email = courier.email ?? '';

    return Row(children: <Widget>[
      LavkooFaceWidget(
          name: name, address: courier.imageFullUrl?.path, size: 54),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(name, style: LavkooType.title.copyWith(color: palette.text)),
            if (phone.isNotEmpty)
              Text(phone,
                  textDirection: TextDirection.ltr,
                  style: LavkooType.note.copyWith(color: palette.secondText)),
          ],
        ),
      ),
      if (email.isNotEmpty)
        LavkooRoundButtonWidget(
          icon: Icons.mail_outline_rounded,
          label: '${getTranslated('email', context)} $name',
          onTap: () => openOutside(
              context, ReachCustomerSheetWidget.mailTo(email).toString()),
        ),
      if (phone.isNotEmpty) ...<Widget>[
        const SizedBox(width: 8),
        LavkooRoundButtonWidget(
          icon: Icons.call_outlined,
          label: '${getTranslated('call', context)} $name',
          onTap: () => openOutside(context, 'tel:$phone'),
        ),
      ],
    ]);
  }
}

class _Company extends StatelessWidget {
  const _Company({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String number = order.thirdPartyTrackingId ?? '';

    return Row(children: <Widget>[
      Container(
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          color: palette.fill,
          border: Border.all(color: palette.border),
          borderRadius: const BorderRadius.vertical(
              top: Radius.circular(27), bottom: Radius.circular(14)),
        ),
        child: Icon(Icons.local_shipping_outlined,
            size: 24, color: palette.accent),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(order.thirdPartyServiceName ?? '',
                style: LavkooType.title.copyWith(color: palette.text)),
            if (number.isNotEmpty)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: LavkooFigureText(number,
                    size: 19, weight: 450, color: palette.secondText),
              ),
          ],
        ),
      ),
      if (number.isNotEmpty)
        LavkooRoundButtonWidget(
          icon: Icons.content_copy_rounded,
          label:
              '${getTranslated('copy', context)} ${getTranslated('third_party_delivery_tracking_id', context)}',
          onTap: () => copyNumber(context, number),
        ),
    ]);
  }
}
