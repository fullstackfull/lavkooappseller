import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';

import 'package:intl/intl.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/add_new_delivery_man_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_details_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_more_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// A delivery man: who he is, whether he is out there now, what he has carried and how it was judged.
class DeliveryManCardWidget extends StatelessWidget {
  final DeliveryMan? deliveryMan;
  final bool isDetails;
  const DeliveryManCardWidget({super.key, this.deliveryMan, this.isDetails = false});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final DeliveryMan rider = deliveryMan!;
    final String name = '${rider.fName ?? ''} ${rider.lName ?? ''}'.trim();
    final bool isOnline = rider.isOnline == 1;
    final String rating = (rider.rating?.isNotEmpty ?? false)
        ? double.parse(rider.rating![0].average!).toStringAsFixed(1)
        : '0';
    final String orders = NumberFormat.compact()
        .format((rider.orders?.isNotEmpty ?? false) ? rider.orders![0].count : 0);

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 4, 14),
      onTap: isDetails
          ? null
          : () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => DeliveryManDetailsScreen(deliveryMan: rider))),
      child: Row(children: [
        LavkooFaceWidget(name: name, address: rider.imageFullUrl?.path, size: 56),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoBold.copyWith(fontSize: 16, color: palette.text)),
            const SizedBox(height: 6),
            Wrap(spacing: 12, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
              LavkooPillWidget(
                text: getTranslated(isOnline ? 'online' : 'offline', context)!,
                color: isOnline ? palette.success : palette.mutedText,
              ),
              Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.star_rounded, size: 18, color: palette.accent),
                const SizedBox(width: 3),
                Text(rating, style: robotoMedium.copyWith(fontSize: 13.5, color: palette.text)),
              ]),
              Text('${getTranslated('orders', context)}: $orders',
                  style: robotoRegular.copyWith(fontSize: 13.5, color: palette.mutedText)),
            ]),
          ]),
        ),
        LavkooMoreWidget(actions: [
          LavkooAction(
            icon: Icons.edit_outlined,
            name: getTranslated('edit', context)!,
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => AddNewDeliveryManScreen(deliveryMan: rider))),
          ),
          LavkooAction(
            icon: Icons.delete_outline_rounded,
            name: getTranslated('delete', context)!,
            isDanger: true,
            onTap: () => LavkooAskWidget.show(
              context,
              title: name,
              note: getTranslated('delete_delivery_man_note', context)!,
              action: getTranslated('delete', context)!,
              onYes: () =>
                  Provider.of<DeliveryManController>(context, listen: false).deleteDeliveryMan(context, rider.id),
            ),
          ),
        ]),
      ]),
    );
  }
}
