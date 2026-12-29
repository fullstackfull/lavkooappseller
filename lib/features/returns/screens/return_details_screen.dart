import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bubble_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/order_details/screens/order_details_screen.dart';
import 'package:syriacosmeticsmanger/features/returns/controllers/return_controller.dart';
import 'package:syriacosmeticsmanger/features/returns/domain/models/return_models.dart';
import 'package:syriacosmeticsmanger/features/returns/widgets/return_deed_sheets.dart';
import 'package:syriacosmeticsmanger/features/returns/widgets/return_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/returns/widgets/return_widgets.dart';
import 'package:syriacosmeticsmanger/helper/copy_number.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One return, and what its refund did to the balance.
///
/// The two decisions live here rather than in a list, because both need the
/// goods in front of you: whether what arrived can be sold again, and whether it
/// should be refused outright.
class ReturnDetailsScreen extends StatefulWidget {
  final int returnId;
  const ReturnDetailsScreen({super.key, required this.returnId});

  @override
  State<ReturnDetailsScreen> createState() => _ReturnDetailsScreenState();
}

class _ReturnDetailsScreenState extends State<ReturnDetailsScreen> {
  @override
  void initState() {
    super.initState();
    _read();
  }

  Future<void> _read() =>
      context.read<ReturnController>().getReturn(widget.returnId);

  @override
  Widget build(BuildContext context) => Consumer<ReturnController>(
        builder: (BuildContext context, ReturnController returns, _) {
          final ReturnShipmentModel? shipment = returns.current;

          return Scaffold(
            appBar: CustomAppBarWidget(
                title: getTranslated('return_details', context)),
            body: shipment == null
                ? LavkooUnreadWidget(
                    why: returns.whyNotRead(ReturnController.oneReturn),
                    again: _read,
                    waiting: const _Bones(),
                  )
                : RefreshIndicator(
                    onRefresh: _read,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                      children: <Widget>[
                        ReturnStageWidget(shipment: shipment)
                            .animateSectionEntrance(index: 0),
                        const SizedBox(height: 20),
                        _Said(shipment: shipment),
                        _Facts(shipment: shipment)
                            .animateSectionEntrance(index: 1),
                        if (returns.ledger.isNotEmpty)
                          _Ledger(lines: returns.ledger),
                      ],
                    ),
                  ),
            bottomNavigationBar: shipment != null && shipment.isOpen
                ? _Foot(shipment: shipment)
                : null,
          );
        },
      );
}

/// Why it comes back in the customer's words, and what the shop wrote to it.
class _Said extends StatelessWidget {
  const _Said({required this.shipment});

  final ReturnShipmentModel shipment;

  @override
  Widget build(BuildContext context) {
    final String reason = shipment.reason?.trim() ?? '';
    final String note = shipment.note?.trim() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (reason.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: LavkooBubbleWidget(
              isMine: false,
              when: getTranslated('reason', context),
              child: LavkooNameText(reason),
            ),
          ),
        if (note.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: LavkooBubbleWidget(
              isMine: true,
              when: getTranslated('note', context),
              child: LavkooNameText(note),
            ),
          ),
      ],
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts({required this.shipment});

  final ReturnShipmentModel shipment;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    Widget fact(String name, String value, {Color? color}) => LavkooFactWidget(
        name: getTranslated(name, context)!, value: value, color: color);
    final String carrier = shipment.carrier?.trim() ?? '';
    final String trackingNumber = shipment.trackingNumber?.trim() ?? '';

    return LavkooGroupWidget(
      title: getTranslated('about_this_return', context)!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (shipment.reference != null)
            fact('reference', shipment.reference!),
          if (shipment.receivedAt != null)
            fact('received_at',
                DayNames.dayAndHour(context, shipment.receivedAt)),
          if (shipment.isRestocked)
            fact('restocked', getTranslated('yes', context)!,
                color: palette.success),
          if (carrier.isNotEmpty) fact('return_carrier', carrier),
          if (trackingNumber.isNotEmpty)
            LavkooFactWidget(
              name: getTranslated('tracking_number', context)!,
              valueWidget: TextButton.icon(
                onPressed: () => copyNumber(context, trackingNumber),
                icon: const Icon(Icons.content_copy_rounded, size: 17),
                label: Text(trackingNumber, textDirection: TextDirection.ltr),
              ),
            ),
          if (shipment.orderId != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: OutlinedButton.icon(
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                        builder: (_) =>
                            OrderDetailsScreen(orderId: shipment.orderId))),
                icon: const Icon(Icons.receipt_long_outlined, size: 18),
                label: Text(
                    '${getTranslated('order', context)} ${shipment.orderId}'),
              ),
            ),
        ],
      ),
    );
  }
}

/// What the refund behind it took from the balance and gave back to it.
class _Ledger extends StatelessWidget {
  const _Ledger({required this.lines});

  final List<ReturnLedgerEntryModel> lines;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooReceiptWidget(
      margin: const EdgeInsets.only(top: 6),
      head: Semantics(
        header: true,
        child: Text(getTranslated('effect_on_your_balance', context)!,
            style: LavkooType.title.copyWith(color: palette.text)),
      ),
      lines: <Widget>[
        for (final ReturnLedgerEntryModel line in lines)
          ReturnLedgerLineWidget(entry: line),
      ],
      foot: Text(getTranslated('commission_on_a_refund_is_given_back', context)!,
          style: LavkooType.note
              .copyWith(height: 1.6, color: palette.mutedText)),
    );
  }
}

/// Over the thumb: the goods are here. That they are on their way can be said before, and not taking them
/// back stands apart.
class _Foot extends StatelessWidget {
  const _Foot({required this.shipment});

  final ReturnShipmentModel shipment;

  @override
  Widget build(BuildContext context) => LavkooBottomBarWidget(
        above: shipment.isAuthorized
            ? SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () =>
                      ReturnOnItsWaySheetWidget.show(context, shipment),
                  icon: const Icon(Icons.local_shipping_outlined, size: 20),
                  label: Text(getTranslated('mark_in_transit', context)!),
                ),
              )
            : null,
        children: <Widget>[
          LavkooGraveButtonWidget(
            text: getTranslated('reject', context)!,
            onPressed: () => RejectReturnSheetWidget.show(context, shipment),
          ),
          FilledButton.icon(
            onPressed: () => ReceiveReturnSheetWidget.show(context, shipment),
            icon: const Icon(Icons.check_rounded, size: 20),
            label: Text(getTranslated('receive_return', context)!),
          ),
        ],
      );
}

class _Bones extends StatelessWidget {
  const _Bones();

  @override
  Widget build(BuildContext context) => ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
        children: const <Widget>[
          LavkooBonesWidget(
              of: LavkooBones.stage, height: 300, padding: EdgeInsets.zero),
          SizedBox(height: 18),
          LavkooBonesWidget(height: 150, padding: EdgeInsets.zero),
        ],
      );
}
