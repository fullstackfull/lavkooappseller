import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/returns/domain/models/return_models.dart';
import 'package:syriacosmeticsmanger/features/returns/enums/return_stand_enum.dart';
import 'package:syriacosmeticsmanger/features/returns/screens/return_details_screen.dart';
import 'package:syriacosmeticsmanger/features/returns/widgets/return_way_widget.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

extension ReturnFacts on ReturnShipmentModel {
  ReturnStand get stand => ReturnStand.of(status);

  /// What comes back. A product the shop no longer has kept no name.
  String goodsName(BuildContext context) =>
      productName ?? getTranslated('a_product_of_your_shop', context)!;

  /// How many pieces, and by which number a product without a name is found.
  String goodsCount(BuildContext context) => listed(context, <String?>[
        Counted.pieces.inWords(context, qty),
        if (productName == null)
          productId == null
              ? '${getTranslated('return_number', context)} \u2066${reference ?? id}\u2069'
              : '${getTranslated('product_number', context)} \u2066$productId\u2069',
      ]);
}

/// Goods on their way back, in the list: the parcel as it stands now in a niche, what is in it, why it
/// comes back, and the way it has before it.
class ReturnCardWidget extends StatelessWidget {
  const ReturnCardWidget({super.key, required this.shipment});

  final ReturnShipmentModel shipment;

  void _open(BuildContext context) => Navigator.push(
      context,
      MaterialPageRoute<void>(
          builder: (_) => ReturnDetailsScreen(returnId: shipment.id)));

  @override
  Widget build(BuildContext context) => shipment.isOpen
      ? _Coming(shipment: shipment, onTap: () => _open(context))
      : _Closed(shipment: shipment, onTap: () => _open(context));
}

class _Coming extends StatelessWidget {
  const _Coming({required this.shipment, required this.onTap});

  final ReturnShipmentModel shipment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet = LavkooType.small
        .copyWith(fontWeight: FontWeight.w500, color: palette.mutedText);
    final String reason = shipment.reason?.trim() ?? '';

    return LavkooPaperWidget(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(children: <Widget>[
            LavkooNicheWidget(
              width: 78,
              height: 88,
              foot: 12,
              child: LavkooSceneWidget(shipment.stand.scene, size: 60),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  LavkooNameText(shipment.goodsName(context),
                      maxLines: 2,
                      style: LavkooType.label.copyWith(
                          fontSize: 15.5, height: 1.4, color: palette.text)),
                  const SizedBox(height: 2),
                  Text(shipment.goodsCount(context),
                      style: quiet.copyWith(color: palette.secondText)),
                  if (reason.isNotEmpty)
                    LavkooNameText(reason,
                        maxLines: 2,
                        style: quiet.copyWith(height: 1.5)),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 14),
          ReturnWayWidget(stand: shipment.stand),
          const SizedBox(height: 8),
          LavkooFairLineWidget(
            words: _Stand(shipment: shipment),
            figure:
                Text(DayNames.ago(context, shipment.createdAt), style: quiet),
          ),
        ],
      ),
    );
  }
}

class _Closed extends StatelessWidget {
  const _Closed({required this.shipment, required this.onTap});

  final ReturnShipmentModel shipment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet = LavkooType.small
        .copyWith(fontWeight: FontWeight.w500, color: palette.mutedText);

    return LavkooPaperWidget(
      corner: 20,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 6),
      padding: const EdgeInsetsDirectional.fromSTEB(12, 11, 14, 11),
      onTap: onTap,
      child: Row(children: <Widget>[
        Icon(shipment.stand.icon,
            size: 22, color: shipment.stand.colorOf(context)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              LavkooNameText(shipment.goodsName(context),
                  maxLines: 1,
                  style: LavkooType.label
                      .copyWith(fontSize: 14.5, color: palette.text)),
              const SizedBox(height: 2),
              LavkooFairLineWidget(
                words: Text(
                    '${shipment.goodsCount(context)}   '
                    '${DayNames.day(context, shipment.createdAt)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: quiet),
                figure: _Stand(shipment: shipment),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}

class _Stand extends StatelessWidget {
  const _Stand({required this.shipment});

  final ReturnShipmentModel shipment;

  @override
  Widget build(BuildContext context) =>
      Text(ReturnStand.inWords(context, shipment.status),
          style: LavkooType.small
              .copyWith(color: shipment.stand.colorOf(context)));
}

/// What a refund did to the balance, in the currency the line names.
class ReturnLedgerLineWidget extends StatelessWidget {
  final ReturnLedgerEntryModel entry;
  const ReturnLedgerLineWidget({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String name = 'ledger_${entry.entryType}';

    return AmountsInWidget(
      currencyCode: entry.currencyCode,
      child: Builder(
        builder: (BuildContext context) => LavkooFactWidget(
          name: getTranslated(name, context) ?? name,
          value: entry.isCredit
              ? '+ ${PriceConverter.convertPrice(context, entry.credit)}'
              : '- ${PriceConverter.convertPrice(context, entry.debit)}',
          color: entry.isCredit ? palette.success : palette.error,
        ),
      ),
    );
  }
}
