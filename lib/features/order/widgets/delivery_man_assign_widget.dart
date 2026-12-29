import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_tap_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/pick_lavkoo_days.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_model.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order/enums/delivery_way_enum.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';
import 'package:intl/intl.dart';

/// Who takes the order to the customer: one of the shop's own couriers, chosen by the face, with a fee
/// and a day, or a company with the number its parcel is followed by.
class DeliveryManAssignWidget extends StatelessWidget {
  const DeliveryManAssignWidget({
    super.key,
    required this.order,
    required this.isLocked,
    required this.hasAsked,
  });

  final Order order;

  /// Nobody is chosen any more for an order that has arrived.
  final bool isLocked;

  /// The button was pressed: a courier who was not chosen is said to be missing.
  final bool hasAsked;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final DeliveryManController couriers =
        context.watch<DeliveryManController>();
    final DeliveryWay way =
        DeliveryWay.values[couriers.selectedDeliveryTypeIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(getTranslated('who_delivers_it', context)!,
            style: LavkooType.title.copyWith(color: palette.text)),
        const SizedBox(height: 12),
        IgnorePointer(
          ignoring: isLocked,
          child: Semantics(
            label: getTranslated('delivery_type', context),
            child: LavkooSegmentsWidget<DeliveryWay>(
              segments: <DeliveryWay, String>{
                for (final DeliveryWay way in DeliveryWay.values)
                  way: getTranslated(way.name, context)!,
              },
              chosen: way,
              onChosen: (DeliveryWay way) =>
                  couriers.setDeliveryTypeIndex(way.index, true),
            ),
          ),
        ),
        if (isLocked)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
                getTranslated(
                    'order_is_delivered_you_cant_change_delivery_man',
                    context)!,
                style: LavkooType.note.copyWith(color: palette.mutedText)),
          ),
        LavkooGrowWidget(
child: Padding(
            padding: const EdgeInsets.only(top: 16),
            child: switch (way) {
              DeliveryWay.notDecided => const SizedBox(width: double.infinity),
              DeliveryWay.ownCourier => _OwnCourier(
                  order: order,
                  couriers: couriers,
                  isLocked: isLocked,
                  hasAsked: hasAsked),
              DeliveryWay.company =>
                _Company(couriers: couriers, isLocked: isLocked),
            },
          ),
        ),
      ],
    );
  }
}

class _OwnCourier extends StatelessWidget {
  const _OwnCourier({
    required this.order,
    required this.couriers,
    required this.isLocked,
    required this.hasAsked,
  });

  final Order order;
  final DeliveryManController couriers;
  final bool isLocked;
  final bool hasAsked;

  static final DateFormat _asTheServerReadsIt = DateFormat('yyyy-MM-dd', 'en');

  bool get _isChosen => (couriers.deliveryManIndex ?? 0) > 0;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextEditingController day =
        couriers.expectedDeliveryDateTextEditingController;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _Faces(couriers: couriers, isLocked: isLocked),
        if (hasAsked && !_isChosen)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(getTranslated('please_select_delivery_man', context)!,
                style: LavkooType.note.copyWith(color: palette.error)),
          ),
        if (_isChosen) ...<Widget>[
          const SizedBox(height: 18),
          LavkooFieldWidget(
            name: getTranslated('additional_delivery_man_fee', context)!,
            child: TextFormField(
              enabled: !isLocked,
              controller: couriers.deliveryManChargeTextEditingController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.allow(RegExp('[0-9.]'))
              ],
              decoration: InputDecoration(
                  hintText: getTranslated('delivery_man_charge', context)),
              validator: (String? fee) =>
                  (fee ?? '').isEmpty && (order.deliverymanCharge ?? 0) > 0
                      ? getTranslated('please_enter_delivery_incentive', context)
                      : null,
            ),
          ),
          LavkooTapFieldWidget(
            label: getTranslated('expected_delivery_date', context)!,
            value: day.text.isEmpty ? null : DayNames.day(context, day.text),
            placeholder: getTranslated('select_date', context),
            icon: Icons.calendar_today_rounded,
            isNamedAbove: true,
            onTap: isLocked ? null : () => _pickTheDay(context, day),
          ),
        ],
      ],
    );
  }

  Future<void> _pickTheDay(
      BuildContext context, TextEditingController day) async {
    final DateTime? picked = await pickLavkooDay(
      context,
      day: DateTime.tryParse(day.text) ?? DateTime.now(),
      first: DateTime(2022),
      last: DateTime(2030),
    );
    if (picked == null) return;
    day.text = _asTheServerReadsIt.format(picked);
    // Redraws the field, whose words are made from the text.
    couriers.setDeliverymanIndex(couriers.deliveryManIndex, true);
  }
}

/// The shop's couriers beside each other. The chosen one stands in the light.
class _Faces extends StatelessWidget {
  const _Faces({required this.couriers, required this.isLocked});

  final DeliveryManController couriers;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final List<DeliveryManModel>? own = couriers.deliveryManList;

    if (own == null) {
      return const LavkooBonesWidget(height: 96, padding: EdgeInsets.zero);
    }
    if (own.isEmpty) {
      return Text(getTranslated('you_have_no_delivery_man', context)!,
          style: LavkooType.note.copyWith(
              height: 1.5, color: LavkooPalette.of(context).secondText));
    }
    return Semantics(
      label: getTranslated('deliveryman', context),
      hint: getTranslated('select_delivery_man', context),
      child: SizedBox(
        height: 108,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          itemCount: own.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (BuildContext context, int index) => _Face(
            name: '${own[index].fName ?? ''} ${own[index].lName ?? ''}'.trim(),
            isChosen: couriers.deliveryManIndex == index + 1,
            onTap: isLocked
                ? null
                : () {
                    LavkooHaptics.selection();
                    couriers.setDeliverymanIndex(index + 1, true);
                  },
          ),
        ),
      ),
    );
  }
}

class _Face extends StatelessWidget {
  const _Face(
      {required this.name, required this.isChosen, required this.onTap});

  final String name;
  final bool isChosen;
  final VoidCallback? onTap;

  static const BorderRadius _niche = BorderRadius.vertical(
      top: Radius.circular(44), bottom: Radius.circular(18));

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      button: true,
      selected: isChosen,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: _niche,
          child: AnimatedContainer(
            duration: LavkooMotion.of(context).duration,
            curve: LavkooMotion.curve,
            width: 88,
            padding: const EdgeInsets.fromLTRB(6, 10, 6, 6),
            decoration: BoxDecoration(
              borderRadius: _niche,
              border: Border.all(
                  color: isChosen ? palette.accent : palette.border,
                  width: isChosen ? 2 : 1),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  palette.accent.withValues(alpha: isChosen ? .05 : 0),
                  palette.accent.withValues(alpha: isChosen ? .28 : .04),
                ],
              ),
            ),
            child: Column(children: <Widget>[
              LavkooFaceWidget(name: name, size: 46),
              const SizedBox(height: 4),
              Expanded(
                child: Center(
                  child: Text(name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: LavkooType.small.copyWith(
                          height: 1.2,
                          color:
                              isChosen ? palette.text : palette.secondText)),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Company extends StatelessWidget {
  const _Company({required this.couriers, required this.isLocked});

  final DeliveryManController couriers;
  final bool isLocked;

  @override
  Widget build(BuildContext context) => Column(children: <Widget>[
        LavkooFieldWidget(
          name: getTranslated('third_party_delivery_service', context)!,
          isRequired: true,
          child: TextFormField(
            enabled: !isLocked,
            controller: couriers.thirdPartyShippingNameTextEditingController,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
                hintText: getTranslated('delivery_service_example', context)),
            validator: (String? name) => (name ?? '').trim().isEmpty
                ? getTranslated('please_enter_delivery_service_name', context)
                : null,
          ),
        ),
        LavkooFieldWidget(
          name: getTranslated('third_party_delivery_tracking_id', context)!,
          note: getTranslated('tracking_number_can_wait', context),
          child: TextFormField(
            enabled: !isLocked,
            controller:
                couriers.thirdPartyShippingTrackingIdTextEditingController,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
                hintText: getTranslated('tracking_id_example', context)),
          ),
        ),
      ]);
}
