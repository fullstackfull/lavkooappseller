import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/shipping/controllers/shipping_controller.dart';
import 'package:syriacosmeticsmanger/features/shipping/domain/models/shipping_model.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/confirmation_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/settings/screens/order_wise_shipping_add_screen.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/utill/images.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_more_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// A way an order reaches the customer: what it costs, how long it takes, and whether it is offered.
class OrderWiseShippingCardWidget extends StatelessWidget {
  final ShippingController? shipProv;
  final ShippingModel? shippingModel;
  final int? index;
  const OrderWiseShippingCardWidget({super.key, this.shipProv, this.shippingModel, this.index});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final ShippingModel way = shippingModel!;
    final bool isOffered = way.status == 1;

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 4, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${way.title}', maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: robotoBold.copyWith(fontSize: 15.5, color: palette.text)),
              Text('${getTranslated('duration', context)}: ${way.duration}',
                  style: robotoRegular.copyWith(fontSize: 13.5, height: 1.6, color: palette.mutedText)),
            ]),
          ),
          const SizedBox(width: 10),
          Semantics(
            label: getTranslated('cost', context),
            child: Text(PriceConverter.convertPrice(context, way.cost),
                style: robotoBold.copyWith(fontSize: 16.5, color: palette.primary)),
          ),
          LavkooMoreWidget(actions: [
            LavkooAction(
              icon: Icons.edit_outlined,
              name: getTranslated('edit', context)!,
              onTap: () => OrderWiseShippingAddScreen.show(context, shipping: way),
            ),
            LavkooAction(
              icon: Icons.delete_outline_rounded,
              name: getTranslated('delete', context)!,
              isDanger: true,
              onTap: () => showDialog(
                context: context,
                builder: (BuildContext context) => ConfirmationDialogWidget(
                  icon: Images.delete,
                  description: getTranslated('are_you_sure_want_to_delete_this_shipping_method', context),
                  onYesPressed: () =>
                      Provider.of<ShippingController>(context, listen: false).deleteShipping(way.id),
                ),
              ),
            ),
          ]),
        ]),
        const Divider(height: 14, endIndent: 12),
        Row(children: [
          Expanded(
            child: Text(getTranslated(isOffered ? 'offered_at_checkout' : 'not_offered_at_checkout', context)!,
                style: robotoRegular.copyWith(
                    fontSize: 13.5, color: isOffered ? palette.success : palette.mutedText)),
          ),
          Switch(
            value: isOffered,
            onChanged: (bool value) => shipProv!.shippingOnOff(context, way.id, value ? 1 : 0, index),
          ),
          const SizedBox(width: 8),
        ]),
      ]),
    );
  }
}
