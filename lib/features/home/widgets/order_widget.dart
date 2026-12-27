import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order_details/screens/order_details_screen.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// One order of the list: who it is from and what it comes to first, then its number, its hour, how it
/// is paid and where it stands.
class OrderWidget extends StatelessWidget {
  final Order orderModel;
  final int? index;

  const OrderWidget({super.key, required this.orderModel, this.index});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet =
        robotoRegular.copyWith(fontSize: 13, color: palette.mutedText);
    final String customer = _customer(context);

    return LavkooCardWidget(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
      corner: 20,
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
              builder: (_) => OrderDetailsScreen(orderId: orderModel.id))),
      child: Column(children: <Widget>[
        Row(children: <Widget>[
          Expanded(
            child: Text(customer.isEmpty ? '#${orderModel.id}' : customer,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: robotoBold.copyWith(fontSize: 15, color: palette.text)),
          ),
          const SizedBox(width: 12),
          AmountsInWidget(
            currencyCode: orderModel.currencyCode,
            child: Builder(
                builder: (BuildContext context) => Text(
                    PriceConverter.convertPrice(
                        context, orderModel.orderAmount ?? 0),
                    style: robotoBold.copyWith(
                        fontSize: 16, color: palette.primary))),
          ),
        ]),
        const SizedBox(height: 7),
        Row(children: <Widget>[
          Expanded(
            child: Wrap(
                spacing: 10,
                runSpacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  if (customer.isNotEmpty)
                    Text('#${orderModel.id}',
                        style: quiet.copyWith(color: palette.text)),
                  if (orderModel.createdAt != null)
                    Text(
                        DateFormat.jm(
                                Localizations.localeOf(context).languageCode)
                            .format(DateTime.parse(orderModel.createdAt!)
                                .toLocal()),
                        style: quiet),
                  if (orderModel.orderType == 'POS')
                    LavkooPillWidget(text: 'POS', color: palette.primary),
                  if (orderModel.paymentMethod?.isNotEmpty ?? false)
                    Text(getTranslated(orderModel.paymentMethod, context) ?? '',
                        style: quiet),
                ]),
          ),
          const SizedBox(width: 10),
          LavkooPillWidget.ofOrder(context,
              status: orderModel.orderStatus,
              text: getTranslated(orderModel.orderStatus ?? '', context) ?? ''),
        ]),
      ]),
    );
  }

  String _customer(BuildContext context) {
    if (orderModel.isGuest ?? false) {
      return orderModel.shippingAddressData?.contactPersonName ??
          orderModel.billingAddressData?.contactPersonName ??
          getTranslated('guest_customer', context) ??
          '';
    }
    return '${orderModel.customer?.fName ?? ''} ${orderModel.customer?.lName ?? ''}'
        .trim();
  }
}
