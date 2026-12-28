import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/returns/controllers/return_controller.dart';
import 'package:syriacosmeticsmanger/features/returns/domain/models/return_models.dart';
import 'package:syriacosmeticsmanger/features/returns/enums/return_stand_enum.dart';
import 'package:syriacosmeticsmanger/features/returns/widgets/return_widgets.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The goods have arrived. Asks the one thing nobody can answer before the parcel is open: whether they
/// can be sold again.
class ReceiveReturnSheetWidget extends StatefulWidget {
  const ReceiveReturnSheetWidget({super.key, required this.shipment});

  final ReturnShipmentModel shipment;

  static Future<void> show(
          BuildContext context, ReturnShipmentModel shipment) =>
      showLavkooSheet<void>(
          context, (_) => ReceiveReturnSheetWidget(shipment: shipment));

  @override
  State<ReceiveReturnSheetWidget> createState() =>
      _ReceiveReturnSheetWidgetState();
}

class _ReceiveReturnSheetWidgetState extends State<ReceiveReturnSheetWidget> {
  bool? _goesBackToTheShelf;
  bool _isAskedAgain = false;

  bool _isAnswered() {
    setState(() => _isAskedAgain = _goesBackToTheShelf == null);

    return !_isAskedAgain;
  }

  void _choose(bool goesBack) => setState(() {
        _goesBackToTheShelf = goesBack;
        _isAskedAgain = false;
      });

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooDeedSheetWidget(
      title: getTranslated('receive_return', context)!,
      action: getTranslated('receive_return', context)!,
      icon: Icons.check_rounded,
      strip: LavkooStrip.parcelPack,
      done: getTranslated('return_was_received', context)!,
      refused: getTranslated('return_did_not_change', context)!,
      mayGo: _isAnswered,
      onDeed: () => context
          .read<ReturnController>()
          .receive(widget.shipment.id, restock: _goesBackToTheShelf!),
      about: (_, __) => _InShort(shipment: widget.shipment),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(getTranslated('can_these_goods_be_sold_again', context)!,
              style: LavkooType.words(15, FontWeight.w500, palette.secondText)
                  .copyWith(height: 1.6)),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: <Widget>[
              Expanded(
                child: _Fate(
                  scene: LavkooScene.shelf,
                  words: getTranslated('yes_restock', context)!,
                  isChosen: _goesBackToTheShelf ?? false,
                  onTap: () => _choose(true),
                ),
              ),
              Expanded(
                child: _Fate(
                  scene: LavkooScene.parcelOpen,
                  words: getTranslated('no_do_not_restock', context)!,
                  isChosen: _goesBackToTheShelf == false,
                  onTap: () => _choose(false),
                ),
              ),
            ],
          ),
          if (_isAskedAgain)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(getTranslated('choose_one_of_the_two', context)!,
                  style: LavkooType.small.copyWith(color: palette.error)),
            ),
        ],
      ),
    );
  }
}

/// Where the goods go from here, drawn.
class _Fate extends StatelessWidget {
  const _Fate({
    required this.scene,
    required this.words,
    required this.isChosen,
    required this.onTap,
  });

  final LavkooScene scene;
  final String words;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isChosen,
      button: true,
      child: LavkooPressWidget(
        onTap: onTap,
        child: Column(children: <Widget>[
          LavkooNicheWidget(
            height: 148,
            isChosen: isChosen,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: LavkooSceneWidget(scene, size: 112),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (isChosen) ...<Widget>[
                Icon(Icons.check_rounded, size: 18, color: palette.accent),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(words,
                    textAlign: TextAlign.center,
                    style: LavkooType.label.copyWith(
                        height: 1.4,
                        color: isChosen ? palette.text : palette.secondText)),
              ),
            ],
          ),
        ]),
      ),
    );
  }
}

/// The customer has sent the goods. The number of the parcel may be written down with it.
class ReturnOnItsWaySheetWidget extends StatefulWidget {
  const ReturnOnItsWaySheetWidget({super.key, required this.shipment});

  final ReturnShipmentModel shipment;

  static Future<void> show(
          BuildContext context, ReturnShipmentModel shipment) =>
      showLavkooSheet<void>(
          context, (_) => ReturnOnItsWaySheetWidget(shipment: shipment));

  @override
  State<ReturnOnItsWaySheetWidget> createState() =>
      _ReturnOnItsWaySheetWidgetState();
}

class _ReturnOnItsWaySheetWidgetState extends State<ReturnOnItsWaySheetWidget> {
  final TextEditingController _trackingNumber = TextEditingController();

  @override
  void dispose() {
    _trackingNumber.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LavkooDeedSheetWidget(
        title: getTranslated('mark_in_transit', context)!,
        action: getTranslated('confirm', context)!,
        icon: Icons.local_shipping_outlined,
        strip: LavkooStrip.vanDrive,
        done: getTranslated('return_is_on_its_way', context)!,
        refused: getTranslated('return_did_not_change', context)!,
        onDeed: () => context.read<ReturnController>().markInTransit(
            widget.shipment.id,
            trackingNumber: _trackingNumber.text.trim()),
        about: (_, __) => _InShort(shipment: widget.shipment),
        child: LavkooFieldWidget(
          name: getTranslated('tracking_number_optional', context)!,
          note: getTranslated('tracking_number_can_be_copied_later', context),
          margin: EdgeInsets.zero,
          child: TextFormField(
            controller: _trackingNumber,
            maxLength: 191,
            textDirection: TextDirection.ltr,
            autocorrect: false,
            decoration: const InputDecoration(counterText: ''),
          ),
        ),
      );
}

/// The shop does not take the goods back, and says why.
class RejectReturnSheetWidget extends StatefulWidget {
  const RejectReturnSheetWidget({super.key, required this.shipment});

  final ReturnShipmentModel shipment;

  static Future<void> show(
          BuildContext context, ReturnShipmentModel shipment) =>
      showLavkooSheet<void>(
          context, (_) => RejectReturnSheetWidget(shipment: shipment));

  @override
  State<RejectReturnSheetWidget> createState() =>
      _RejectReturnSheetWidgetState();
}

class _RejectReturnSheetWidgetState extends State<RejectReturnSheetWidget> {
  static const int _longest = 255;

  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LavkooDeedSheetWidget(
        title: getTranslated('reject_return', context)!,
        action: getTranslated('reject', context)!,
        isGrave: true,
        done: getTranslated('return_was_rejected', context)!,
        refused: getTranslated('return_did_not_change', context)!,
        mayGo: () => _form.currentState!.validate(),
        onDeed: () => context
            .read<ReturnController>()
            .reject(widget.shipment.id, reason: _reason.text.trim()),
        about: (_, __) => _InShort(shipment: widget.shipment),
        child: Form(
          key: _form,
          child: LavkooFieldWidget(
            name: getTranslated('reason', context)!,
            isRequired: true,
            margin: EdgeInsets.zero,
            child: TextFormField(
              controller: _reason,
              minLines: 2,
              maxLines: 4,
              maxLength: _longest,
              textCapitalization: TextCapitalization.sentences,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (String? reason) =>
                  (reason?.trim().isNotEmpty ?? false)
                      ? null
                      : getTranslated('note_required', context),
            ),
          ),
        ),
      );
}

/// Which goods it is about; it stays in sight when the answer comes.
class _InShort extends StatelessWidget {
  const _InShort({required this.shipment});

  final ReturnShipmentModel shipment;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(children: <Widget>[
        Icon(ReturnStand.authorized.icon, size: 26, color: palette.accent),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(shipment.goodsName(context),
                  style: LavkooType.label.copyWith(
                      fontSize: 15.5, height: 1.4, color: palette.text)),
              Text(Counted.pieces.inWords(context, shipment.qty),
                  style: LavkooType.note.copyWith(color: palette.mutedText)),
            ],
          ),
        ),
      ]),
    );
  }
}
