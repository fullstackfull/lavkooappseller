import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/settings/widgets/choose_shipping_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/shipping/controllers/shipping_controller.dart';
import 'package:syriacosmeticsmanger/features/shipping/domain/way_of_charging.dart';
import 'package:syriacosmeticsmanger/features/shipping/widgets/way_of_charging_picture.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What a way of charging means, drawn, and whether the customers of the shop pay by it today.
class WayOfChargingStageWidget extends StatelessWidget {
  const WayOfChargingStageWidget({super.key, required this.way});

  final WayOfCharging way;

  @override
  Widget build(BuildContext context) {
    final WayOfCharging? inUse =
        context.select((ShippingController shipping) => shipping.wayInUse);

    return LavkooStageWidget(
      margin: const EdgeInsets.only(bottom: 18),
      child: Builder(
        builder: (BuildContext context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: <Widget>[
            Text(getTranslated(way.means, context)!,
                style: LavkooType.title.copyWith(
                    height: 1.45, color: LavkooPalette.of(context).text)),
            Row(spacing: 16, children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: <Widget>[
                    if (inUse != null) ..._standing(context, inUse),
                  ],
                ),
              ),
              WayOfChargingPicture(
                  way: way, width: 120, isLit: inUse == null || inUse == way),
            ]),
          ],
        ),
      ),
    );
  }

  List<Widget> _standing(BuildContext context, WayOfCharging inUse) {
    final LavkooPalette palette = LavkooPalette.of(context);

    if (inUse == way) {
      return <Widget>[
        Row(spacing: 8, children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
                color: palette.accentBright, shape: BoxShape.circle),
            child: const SizedBox.square(dimension: 8),
          ),
          Expanded(
            child: Text(getTranslated('your_shop_charges_this_way', context)!,
                style: LavkooType.note.copyWith(color: palette.secondText)),
          ),
        ]),
      ];
    }

    return <Widget>[
      Text(
          getTranslated('these_prices_do_not_count_yet', context)!
              .replaceFirst('{way}', getTranslated(inUse.wire, context)!),
          style:
              LavkooType.note.copyWith(height: 1.5, color: palette.secondText)),
      OutlinedButton(
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
        onPressed: () => showLavkooSheet<void>(
            context, (_) => ChooseShippingDialogWidget(first: way)),
        child: Text(getTranslated('charge_this_way', context)!),
      ),
    ];
  }
}
