import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/offline_sales_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/outbox_policy.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pending_pos_order.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pos_customer_id.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/write_off_sale_dialog.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The sales the shop has to look at: those the offline outbox could not send, and those that have waited too long without having failed. Each stays on the device with its age and the reason
/// the server gave, until it is sent, removed or written off: a sale is the only record of money taken at the counter, so the app never deletes one by itself.
class FailedSalesSheet extends StatelessWidget {
  const FailedSalesSheet({super.key, this.formatAmount = amountText});

  /// How the amount of a sale is written. It is the shop's currency format; a test gives its own, because that format needs the providers of the whole app.
  final String Function(BuildContext context, double amount) formatAmount;

  static String amountText(BuildContext context, double amount) => PriceConverter.convertPrice(context, amount);

  /// Who may write a sale off is asked again here: the question that went out with the sale met the same broken network.
  static Future<void> show(BuildContext context) {
    Provider.of<OfflineSalesController>(context, listen: false).readAuthority();

    return showLavkooSheet<void>(context, (BuildContext sheetContext) => const FailedSalesSheet());
  }

  /// The failed sales are not replayed by themselves, so a retry that only replays would do nothing when every sale has failed.
  static VoidCallback? retryOf(OfflineSalesController offline) =>
      offline.isOnline ? () => offline.failedCount > 0 ? offline.retryFailedSales() : offline.syncPending() : null;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final OfflineSalesController offline = context.watch<OfflineSalesController>();
    final List<PendingPosOrder> sales = offline.salesNeedingAttention;

    return LavkooSheetWidget(
      title: getTranslated('sales_not_sent', context)!,
      actions: <Widget>[
        OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(getTranslated('close', context)!)),
        if (sales.isNotEmpty)
          LavkooBusyButtonWidget(
              text: getTranslated('retry', context)!,
              isBusy: offline.isSyncing,
              onPressed: retryOf(offline)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(spacing: 14, children: <Widget>[
            const LavkooSceneWidget(LavkooScene.hourglass, size: 72),
            Expanded(
              child: Text(getTranslated('sales_not_sent_explained', context)!,
                  style: LavkooType.note
                      .copyWith(height: 1.6, color: palette.secondText)),
            ),
          ]),
          for (final PendingPosOrder sale in sales)
            UnsentSaleWidget(order: sale, formatAmount: formatAmount),
          // A retry gives a failed sale its attempts back, so the list is empty while the sales are still unsent: the sheet says how many wait, and never that everything is synced.
          if (sales.isEmpty && offline.hasPending)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                  '${getTranslated('unsynced_sales', context)}: ${offline.pendingCount}',
                  style: LavkooType.title.copyWith(color: palette.text)),
            ),
        ],
      ),
    );
  }
}

/// A sale that is still on the device: whose it is and what it comes to, since when it waits and why, and what this person may do about it.
class UnsentSaleWidget extends StatelessWidget {
  const UnsentSaleWidget({super.key, required this.order, required this.formatAmount});

  final PendingPosOrder order;
  final String Function(BuildContext context, double amount) formatAmount;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final OfflineSalesController offline = Provider.of<OfflineSalesController>(context, listen: false);
    final String? reason = order.lastError == OfflineSalesController.refusedWithoutReason ? getTranslated('something_went_wrong', context) : order.lastError;
    final bool isOverdue = offline.isOverdue(order);

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.only(top: 16),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: palette.border))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _WhoseAndHowMuch(
              customer: _customerOf(context),
              since: DayNames.dayAndHour(context, order.createdAt),
              amount: formatAmount(context, order.orderAmount)),
          if (isOverdue)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Wrap(spacing: 12, children: <Widget>[
                for (final String word in <String>[
                  getTranslated('sale_overdue', context)!,
                  '${getTranslated('days_waited', context)}: ${offline.daysWaited(order)}',
                ])
                  Text(word,
                      style: LavkooType.label.copyWith(color: palette.warning)),
              ]),
            ),
          if (reason != null && reason.isNotEmpty) _TheReason(reason),
          _whatMayBeDone(context, offline, isOverdue: isOverdue),
        ],
      ),
    );
  }

  String _customerOf(BuildContext context) =>
      order.customerName == PosCustomerId.walkInName ? getTranslated('walk_in_customer', context)! : order.customerName;

  /// The row offers what this person may do with the sale and nothing that would refuse them. Retry is offered below the list for all of them, because a sale the server would now accept must still be
  /// sendable (K-06/K-12).
  Widget _whatMayBeDone(BuildContext context, OfflineSalesController offline, {required bool isOverdue}) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: switch (offline.removalOf(order)) {
          SaleRemoval.byWhoTookIt => LavkooGraveButtonWidget(
              text: getTranslated('remove_sale', context)!,
              icon: Icons.delete_outline_rounded,
              onPressed: () => _confirmRemoval(context)),
          SaleRemoval.writtenOff => LavkooGraveButtonWidget(
              text: getTranslated('write_off_sale', context)!,
              icon: Icons.assignment_late_outlined,
              onPressed: offline.isOnline ? () => _writeOff(context) : null),
          SaleRemoval.none => Text(
              getTranslated(isOverdue ? 'sale_overdue_explained' : 'sale_of_another_person_explained', context)!,
              style: LavkooType.note.copyWith(height: 1.6, color: LavkooPalette.of(context).secondText)),
        },
      );

  Future<void> _writeOff(BuildContext context) {
    final OfflineSalesController offline = Provider.of<OfflineSalesController>(context, listen: false);
    final String amount = formatAmount(context, order.orderAmount);

    return showLavkooSheet<void>(
      context,
      (_) => WriteOffSaleDialog(
        sale: _WhoseAndHowMuch(
            customer: _customerOf(context),
            since: DayNames.dayAndHour(context, order.createdAt),
            amount: amount),
        onWriteOff: (String reason) => offline.writeOff(order.id, reason: reason, amountAsShown: amount),
      ),
    );
  }

  Future<void> _confirmRemoval(BuildContext context) async {
    final OfflineSalesController offline = Provider.of<OfflineSalesController>(context, listen: false);
    bool? confirmed;
    await LavkooAskWidget.show(context,
        title: getTranslated('remove_sale', context)!,
        note: getTranslated('remove_sale_confirmation', context)!,
        action: getTranslated('delete', context)!,
        onYes: () => confirmed = true);

    if (confirmed == true) {
      await offline.remove(order.id);
    }
  }
}

class _WhoseAndHowMuch extends StatelessWidget {
  const _WhoseAndHowMuch({required this.customer, required this.since, required this.amount});

  final String customer;
  final String since;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            LavkooNameText(customer, maxLines: 2, style: LavkooType.title.copyWith(color: palette.text)),
            Text(since, style: LavkooType.note.copyWith(color: palette.mutedText)),
          ],
        ),
      ),
      const SizedBox(width: 12),
      LavkooFigureText(amount, size: 26, color: palette.text),
    ]);
  }
}

/// What the server said, in its own words.
class _TheReason extends StatelessWidget {
  const _TheReason(this.reason);

  final String reason;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsetsDirectional.only(start: 12),
      decoration: BoxDecoration(
          border: BorderDirectional(start: BorderSide(width: 2, color: palette.warning))),
      child: LavkooNameText('${getTranslated('reason', context)}: $reason',
          style: LavkooType.note.copyWith(height: 1.55, color: palette.text)),
    );
  }
}
