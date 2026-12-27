import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:url_launcher/url_launcher.dart';

/// Who ordered, and the two ways to reach them.
class CustomerContactWidget extends StatelessWidget {
  final Order? orderModel;
  const CustomerContactWidget({super.key, this.orderModel});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Order order = orderModel!;
    final bool isGuest = order.isGuest ?? false;
    final bool isKnown = order.customerId != 0;
    final BillingAddressData? address =
        order.shippingAddressData ?? order.billingAddressData;

    final String name = isGuest
        ? address?.contactPersonName ?? ''
        : '${order.customer?.fName ?? ''} ${order.customer?.lName ?? ''}'
            .trim();
    final String phone =
        (isGuest ? address?.phone : order.customer?.phone) ?? '';
    final String email =
        (isGuest ? address?.email : order.customer?.email) ?? '';
    final String place = <String?>[address?.city, address?.country]
        .where((String? part) => part != null && part.isNotEmpty)
        .join(', ');

    return LavkooGroupWidget(
      title: isGuest
          ? '${getTranslated('customer_info', context)} (${getTranslated('guest_customer', context)})'
          : getTranslated('customer_info', context) ?? '',
      child: Row(children: <Widget>[
        ClipOval(
          child: CustomImageWidget(
              height: 48,
              width: 48,
              fit: BoxFit.cover,
              image: '${order.customer?.imageFullPath?.path}'),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(name,
                    style: robotoBold.copyWith(
                        fontSize: 15, color: palette.text)),
                if (isKnown && isGuest && place.isNotEmpty)
                  Text(place,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: robotoRegular.copyWith(
                          fontSize: Dimensions.fontSizeDefault,
                          color: palette.mutedText)),
              ]),
        ),
        if (isKnown) ...<Widget>[
          LavkooIconButtonWidget(
            icon: Icons.mail_outline_rounded,
            label: getTranslated('email', context) ?? '',
            isDimmed: email.isEmpty,
            onTap: email.isEmpty ? null : () => _open(context, _mail(email)),
          ),
          const SizedBox(width: 8),
          LavkooIconButtonWidget(
            icon: Icons.call_outlined,
            label: getTranslated('call', context) ?? '',
            isDimmed: phone.isEmpty,
            onTap: phone.isEmpty
                ? null
                : () => _open(context, Uri(scheme: 'tel', path: phone)),
          ),
        ],
      ]),
    );
  }

  Uri _mail(String email) => Uri(
      scheme: 'mailto',
      path: email,
      query: Uri.encodeFull('subject=Support&body='));

  Future<void> _open(BuildContext context, Uri url) async {
    if (await launchUrl(url).catchError((Object _) => false) || !context.mounted) return;

    showCustomSnackBarWidget(getTranslated('can_not_launch', context), context);
  }
}
