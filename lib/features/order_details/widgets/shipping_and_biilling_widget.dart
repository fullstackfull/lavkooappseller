import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order/screens/edit_address_screen.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/show_on_map_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// Where the order goes and who it is billed to, each of them open to correction until the order leaves.
class ShippingAndBillingWidget extends StatelessWidget {
  final Order? orderModel;
  final bool? onlyDigital;
  final String orderType;
  const ShippingAndBillingWidget(
      {super.key, this.orderModel, this.onlyDigital, required this.orderType});

  static const Set<String> _onItsWay = <String>{
    'out_for_delivery',
    'delivered',
    'returned',
  };

  @override
  Widget build(BuildContext context) {
    final BillingAddressData? shipping =
        onlyDigital ?? false ? null : orderModel?.shippingAddressData;
    final BillingAddressData? billing = orderModel?.billingAddressData;
    final bool isSame = shipping != null && shipping.id == billing?.id;
    final bool hasMap = Provider.of<SplashController>(context, listen: false)
                .configModel
                ?.mapApiStatus ==
            1 &&
        orderModel?.shippingAddressData != null;

    if (orderModel?.orderType == 'POS') return const SizedBox();

    return LavkooGroupWidget(
      title: getTranslated('address_info', context) ?? '',
      trailing: hasMap
          ? TextButton.icon(
              onPressed: () => _showMap(context),
              icon: const Icon(Icons.map_outlined, size: 18),
              label: Text(getTranslated('show_on_map', context) ?? '',
                  style: robotoMedium.copyWith(
                      fontSize: Dimensions.fontSizeDefault)),
            )
          : null,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (shipping != null)
              _Address(
                title: getTranslated('shipping_address', context) ?? '',
                address: shipping,
                onEdit: _editOf(context, shipping, isBilling: false),
              ),
            if (shipping != null && billing != null) const Divider(height: 24),
            if (billing != null)
              _Address(
                title: getTranslated('billing_address', context) ?? '',
                address: isSame ? null : billing,
                onEdit: _editOf(context, billing, isBilling: true),
              ),
          ]),
    );
  }

  VoidCallback? _editOf(BuildContext context, BillingAddressData address,
      {required bool isBilling}) {
    if (_onItsWay.contains(orderModel?.orderStatus)) return null;

    return () => Navigator.push(
        context,
        MaterialPageRoute<void>(
            builder: (_) => EditAddressScreen(
                  isBilling: isBilling,
                  orderId: orderModel?.id.toString(),
                  address: address.address ?? '',
                  city: address.city ?? '',
                  zip: address.zip ?? '',
                  name: address.contactPersonName ?? '',
                  email: address.email ?? '',
                  number: address.phone ?? '',
                  lat: address.latitude ?? '0',
                  lng: address.longitude ?? '0',
                )));
  }

  void _showMap(BuildContext context) {
    final BillingAddressData address = context
        .read<OrderDetailsController>()
        .getAddressForMap(
            orderModel!.shippingAddressData!, orderModel!.billingAddressData);

    showDialog<void>(
        context: context,
        builder: (_) => ShowOnMapDialogWidget(billingAddressData: address));
  }
}

class _Address extends StatelessWidget {
  const _Address(
      {required this.title, required this.address, required this.onEdit});

  final String title;

  /// Null where it is the address the order goes to.
  final BillingAddressData? address;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet = robotoRegular.copyWith(
        fontSize: 13.5, height: 1.6, color: palette.mutedText);

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      Expanded(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: quiet.copyWith(fontSize: 12.5)),
              const SizedBox(height: 2),
              if (address == null)
                Text(getTranslated('same_as_shipping_address', context) ?? '',
                    style: robotoMedium.copyWith(
                        fontSize: 14, color: palette.text))
              else ...<Widget>[
                Text(address!.contactPersonName ?? '',
                    style: robotoBold.copyWith(
                        fontSize: 14.5, color: palette.text)),
                if (_has(address!.phone))
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: SelectableText(address!.phone!, style: quiet),
                  ),
                if (_has(address!.address))
                  Text(address!.address!,
                      style: quiet.copyWith(color: palette.text)),
                Text(_place(context, address!), style: quiet),
              ],
            ]),
      ),
      if (onEdit != null)
        LavkooIconButtonWidget(
          icon: Icons.edit_location_alt_outlined,
          label: '${getTranslated('edit', context)} $title',
          onTap: onEdit,
        ),
    ]);
  }

  bool _has(String? part) =>
      part != null && part.trim().isNotEmpty && part != 'null';

  /// City, post code, country and the kind of the place, as far as the order holds them.
  String _place(BuildContext context, BillingAddressData address) => <String?>[
        address.city,
        address.zip,
        address.country,
        _kind(context, address.addressType),
      ].where(_has).join(' · ');

  String? _kind(BuildContext context, String? type) {
    final String key = 'place_${type?.toLowerCase()}';
    final String? name = getTranslated(key, context);
    return name == key ? type : name;
  }
}
