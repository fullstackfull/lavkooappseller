import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/returns/domain/models/return_models.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';

/// Where a return has got to, in one word and one colour.
///
/// Restocked and received are deliberately different: both mean the goods
/// arrived, but only one means they can be sold again, and that is the
/// difference a seller is actually looking for.
class ReturnStatusChip extends StatelessWidget {
  final String status;
  const ReturnStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final Color color = colorFor(context, status);

    return LavkooPillWidget(text: getTranslated('return_status_$status', context) ?? status, color: color);
  }

  static Color colorFor(BuildContext context, String status) => switch (status) {
        'restocked' => LavkooPalette.of(context).success,
        'received' => Theme.of(context).hintColor,
        'rejected' => Theme.of(context).colorScheme.error,
        'in_transit' => LavkooPalette.of(context).warning,
        _ => Theme.of(context).primaryColor,
      };
}

class ReturnCardWidget extends StatelessWidget {
  final ReturnShipmentModel shipment;
  final VoidCallback? onTap;
  const ReturnCardWidget({super.key, required this.shipment, this.onTap});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet = robotoRegular.copyWith(fontSize: 13, height: 1.5, color: palette.mutedText);

    return LavkooCardWidget(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Text(shipment.productName ?? shipment.reference ?? '#${shipment.id}',
                maxLines: 2, overflow: TextOverflow.ellipsis,
                style: robotoBold.copyWith(fontSize: 15, height: 1.45, color: palette.text)),
          ),
          const SizedBox(width: 10),
          ReturnStatusChip(status: shipment.status),
        ]),
        const SizedBox(height: 4),
        Text(
          [
            '${getTranslated('quantity', context) ?? ''} ${shipment.qty}',
            if (shipment.createdAt != null) DateConverter.isoStringToLocalDateOnly(shipment.createdAt!),
            if (shipment.reference != null) shipment.reference!,
          ].join('  ·  '),
          maxLines: 1, overflow: TextOverflow.ellipsis, style: quiet,
        ),
        if (shipment.reason != null && shipment.reason!.isNotEmpty)
          Text(shipment.reason!, maxLines: 2, overflow: TextOverflow.ellipsis, style: quiet.copyWith(color: palette.text)),
      ]),
    );
  }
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
              ? PriceConverter.convertPrice(context, entry.credit)
              : '- ${PriceConverter.convertPrice(context, entry.debit)}',
          color: entry.isCredit ? palette.success : palette.error,
        ),
      ),
    );
  }
}
