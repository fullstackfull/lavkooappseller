import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/returns/controllers/return_controller.dart';
import 'package:syriacosmeticsmanger/features/returns/domain/models/return_models.dart';
import 'package:syriacosmeticsmanger/features/returns/widgets/return_widgets.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';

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
  String? _refusal;

  @override
  void initState() {
    super.initState();
    Provider.of<ReturnController>(context, listen: false).getReturn(widget.returnId);
  }

  Future<void> _run(Future<String?> Function() action) async {
    final String? refusal = await action();
    if (!mounted) return;
    setState(() => _refusal = refusal);
  }

  /// Receiving asks the one question nobody can answer before opening the box.
  Future<void> _receive(ReturnController returns) async {
    final bool? restock = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(getTranslated('receive_return', dialogContext) ?? '',
            style: robotoBold.copyWith(fontSize: 17)),
        content: Text(getTranslated('can_these_goods_be_sold_again', dialogContext) ?? '',
            style: robotoRegular.copyWith(fontSize: 14.5, height: 1.6)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(getTranslated('no_do_not_restock', dialogContext) ?? ''),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(getTranslated('yes_restock', dialogContext) ?? ''),
          ),
        ],
      ),
    );

    if (restock == null || !mounted) return;
    await _run(() => returns.receive(widget.returnId, restock: restock));
  }

  /// The words the seller wrote, or null when they went back.
  Future<String?> _ask({required String title, required String label, required String action, bool isRequired = false, int? maxLength}) =>
      showLavkooSheet<String>(context, (_) => _AskSheet(title: title, label: label, action: action, isRequired: isRequired, maxLength: maxLength));

  Future<void> _reject(ReturnController returns) async {
    final String? reason = await _ask(
      title: getTranslated('reject_return', context) ?? '',
      label: getTranslated('reason', context) ?? '',
      action: getTranslated('reject', context) ?? '',
      isRequired: true,
      maxLength: 255,
    );

    if (reason == null || reason.isEmpty || !mounted) return;
    await _run(() => returns.reject(widget.returnId, reason: reason));
  }

  Future<void> _markInTransit(ReturnController returns) async {
    final String? tracking = await _ask(
      title: getTranslated('mark_in_transit', context) ?? '',
      label: getTranslated('tracking_number_optional', context) ?? '',
      action: getTranslated('confirm', context) ?? '',
    );

    if (tracking == null || !mounted) return;
    await _run(() => returns.markInTransit(widget.returnId, trackingNumber: tracking));
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('return_details', context)),
      body: Consumer<ReturnController>(
        builder: (context, returns, _) {
          final ReturnShipmentModel? shipment = returns.current;
          if (shipment == null) return const LavkooBonesWidget(height: 170, count: 3, padding: EdgeInsets.fromLTRB(16, 4, 16, 0));

          return Column(children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  if (_refusal != null)
                    LavkooNoticeWidget(icon: Icons.error_outline_rounded, color: palette.error, child: Text(_refusal!)),

                  LavkooCardWidget(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(
                          child: Text(shipment.productName ?? shipment.reference ?? '#${shipment.id}',
                              style: robotoBold.copyWith(fontSize: 17, height: 1.45, color: palette.text)),
                        ),
                        const SizedBox(width: 10),
                        ReturnStatusChip(status: shipment.status),
                      ]),
                      const Divider(height: 25),
                      _fact('reference', shipment.reference ?? '—'),
                      _fact('quantity', '${shipment.qty}'),
                      if (shipment.reason != null && shipment.reason!.isNotEmpty) _fact('reason', shipment.reason!),
                      if (shipment.orderId != null) _fact('order', '#${shipment.orderId}'),
                      if (shipment.trackingNumber != null && shipment.trackingNumber!.isNotEmpty) _fact('tracking_number', shipment.trackingNumber!),
                      if (shipment.receivedAt != null) _fact('received_at', DateConverter.isoStringToLocalDateAndTime(shipment.receivedAt!)),
                      if (shipment.isRestocked) _fact('restocked', getTranslated('yes', context) ?? '', color: palette.success),
                      if (shipment.note != null && shipment.note!.isNotEmpty) _fact('note', shipment.note!),
                    ]),
                  ),

                  if (returns.ledger.isNotEmpty)
                    LavkooGroupWidget(
                      title: getTranslated('effect_on_your_balance', context) ?? '',
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        for (final entry in returns.ledger)
                          _fact(
                            'ledger_${entry.entryType}',
                            entry.isCredit
                                ? PriceConverter.convertPrice(context, entry.credit)
                                : '- ${PriceConverter.convertPrice(context, entry.debit)}',
                            color: entry.isCredit ? palette.success : palette.error,
                          ),
                        const SizedBox(height: 8),
                        Text(getTranslated('commission_on_a_refund_is_given_back', context) ?? '',
                            style: robotoRegular.copyWith(fontSize: 12.5, height: 1.5, color: palette.mutedText)),
                      ]),
                    ),
                ],
              ),
            ),
            if (shipment.isOpen) _actions(returns, shipment),
          ]);
        },
      ),
    );
  }

  Widget _fact(String name, String value, {Color? color}) =>
      LavkooFactWidget(name: getTranslated(name, context) ?? name, value: value, color: color);

  Widget _actions(ReturnController returns, ReturnShipmentModel shipment) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooBottomBarWidget(
      isShareEven: true,
      above: shipment.isAuthorized
          ? SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: returns.isActing ? null : () => _markInTransit(returns),
                icon: const Icon(Icons.local_shipping_outlined, size: 20),
                label: Text(getTranslated('mark_in_transit', context) ?? ''),
              ),
            )
          : null,
      children: [
        OutlinedButton(
          style: OutlinedButton.styleFrom(foregroundColor: palette.error, side: BorderSide(color: palette.error)),
          onPressed: returns.isActing ? null : () => _reject(returns),
          child: Text(getTranslated('reject_return', context) ?? ''),
        ),
        LavkooBusyButtonWidget(
          text: getTranslated('receive_return', context) ?? '',
          isBusy: returns.isActing,
          onPressed: () => _receive(returns),
        ),
      ],
    );
  }
}

/// One question answered in words, with the action it is asked for.
class _AskSheet extends StatefulWidget {
  const _AskSheet({required this.title, required this.label, required this.action, required this.isRequired, this.maxLength});

  final String title;
  final String label;
  final String action;
  final bool isRequired;
  final int? maxLength;

  @override
  State<_AskSheet> createState() => _AskSheetState();
}

class _AskSheetState extends State<_AskSheet> {
  String _answer = '';

  @override
  Widget build(BuildContext context) => LavkooSheetWidget(
    title: widget.title,
    actions: [
      OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: Text(getTranslated('cancel', context) ?? '')),
      FilledButton(
        onPressed: widget.isRequired && _answer.trim().isEmpty ? null : () => Navigator.of(context).pop(_answer.trim()),
        child: Text(widget.action),
      ),
    ],
    child: Padding(
      padding: const EdgeInsets.only(top: 8),
      child: TextField(
        autofocus: true,
        maxLength: widget.maxLength,
        onChanged: (String answer) => setState(() => _answer = answer),
        decoration: InputDecoration(labelText: widget.label),
      ),
    ),
  );
}
