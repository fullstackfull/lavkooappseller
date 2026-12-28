import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_more_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/helper/rider_words.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/add_new_delivery_man_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/delivery_man_details_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/rider_face_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/rider_state_widget.dart';
import 'package:syriacosmeticsmanger/helper/open_outside.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A delivery man in the list of all: his face, how he stands, and the call one touch away.
class DeliveryManCardWidget extends StatelessWidget {
  const DeliveryManCardWidget({super.key, required this.deliveryMan});

  final DeliveryMan deliveryMan;

  void _open(BuildContext context, Widget page) => Navigator.push(
      context, MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final DeliveryMan rider = deliveryMan;

    return LavkooPressWidget(
      onTap: () =>
          _open(context, DeliveryManDetailsScreen(deliveryMan: rider)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(children: <Widget>[
          RiderFaceWidget(
              name: rider.fullName,
              address: rider.imageFullUrl?.path,
              isWorking: rider.isWorkingNow,
              size: 66),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: <Widget>[
                LavkooNameText(rider.fullName,
                    maxLines: 2,
                    style: LavkooType.title
                        .copyWith(fontSize: 17, color: palette.text)),
                RiderStateWidget(rider: rider),
              ],
            ),
          ),
          if (rider.fullPhone.isNotEmpty)
            LavkooRoundButtonWidget(
              icon: Icons.call_rounded,
              label: '${getTranslated('call', context)} ${rider.fullName}',
              onTap: () => openOutside(context, 'tel:${rider.fullPhone}'),
            ),
          LavkooMoreWidget(actions: _acts(context)),
        ]),
      ),
    );
  }

  List<LavkooAction> _acts(BuildContext context) => <LavkooAction>[
        LavkooAction(
          icon: Icons.edit_outlined,
          name: getTranslated('edit', context)!,
          onTap: () => _open(
              context, AddNewDeliveryManScreen(deliveryMan: deliveryMan)),
        ),
        LavkooAction(
          icon: Icons.delete_outline_rounded,
          name: getTranslated('delete', context)!,
          isDanger: true,
          onTap: () => LavkooAskWidget.show(
            context,
            title: deliveryMan.fullName,
            note: getTranslated('delete_delivery_man_note', context)!,
            action: getTranslated('delete', context)!,
            onYes: () => context
                .read<DeliveryManController>()
                .deleteDeliveryMan(context, deliveryMan.id),
          ),
        ),
      ];
}
