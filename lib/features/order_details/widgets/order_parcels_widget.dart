import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_state_mark.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_parcel_model.dart';
import 'package:syriacosmeticsmanger/helper/copy_number.dart';
import 'package:syriacosmeticsmanger/helper/open_outside.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The parcels the platform sends for this order, each with its state, this shop's goods in it and the number it is followed by. Nothing
/// where it sends none.
class OrderParcelsWidget extends StatelessWidget {
  const OrderParcelsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final List<OrderParcelModel> parcels =
        context.watch<OrderDetailsController>().parcels;
    if (parcels.isEmpty) return const SizedBox.shrink();

    return LavkooGroupWidget(
      title: getTranslated('the_parcels_of_this_order', context)!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final (int place, OrderParcelModel parcel)
              in parcels.indexed) ...<Widget>[
            if (place > 0) const Divider(height: 25),
            _Parcel(parcel),
          ],
        ],
      ),
    );
  }
}

class _Parcel extends StatelessWidget {
  const _Parcel(this.parcel);

  final OrderParcelModel parcel;

  static LavkooState _markOf(String state) => switch (state) {
        'booked' => LavkooState.confirmed,
        'processing' => LavkooState.prepared,
        'in_transit' ||
        'out_for_delivery' ||
        'partially_delivered' =>
          LavkooState.onTheRoad,
        'delivered' => LavkooState.delivered,
        'returned' || 'cancelled' => LavkooState.gone,
        _ => LavkooState.waiting,
      };

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? number = parcel.trackingNumber;
    final Uri? page = parcel.trackingPage;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: LavkooStateMark(_markOf(parcel.state), size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('${getTranslated('parcel', context)} ${parcel.number}',
                  style: LavkooType.words(16, FontWeight.w700)
                      .copyWith(color: palette.text)),
              Text(parcel.stateInWords,
                  style: LavkooType.note.copyWith(color: palette.secondText)),
              const SizedBox(height: 6),
              for (final ({String name, int quantity}) item in parcel.goods)
                Text('\u2068${item.name}\u2069 × ${item.quantity}',
                    style: LavkooType.note.copyWith(color: palette.text)),
              if (number != null) ...<Widget>[
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: LavkooFigureText(number,
                      size: 17, weight: 450, color: palette.secondText),
                ),
              ],
            ],
          ),
        ),
        if (number != null) ...<Widget>[
          const SizedBox(width: 8),
          LavkooRoundButtonWidget(
            icon: Icons.content_copy_rounded,
            label:
                '${getTranslated('copy', context)} ${getTranslated('tracking_number', context)}',
            onTap: () => copyNumber(context, number),
          ),
        ],
        if (page != null) ...<Widget>[
          const SizedBox(width: 8),
          LavkooRoundButtonWidget(
            icon: Icons.open_in_new_rounded,
            label:
                '${getTranslated('follow_the_parcel', context)} ${parcel.number}',
            onTap: () => openOutside(context, '$page'),
          ),
        ],
      ],
    );
  }
}
