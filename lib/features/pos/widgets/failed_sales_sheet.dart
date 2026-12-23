import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/offline_sales_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/outbox_policy.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/pending_pos_order.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/unsent_sale_server.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/write_off_sale_dialog.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The sales the shop has to look at: those the offline outbox could not send, and those that have waited too long without having failed. Each stays on the device with its age and the reason
/// the server gave, until it is sent, removed or written off: a sale is the only record of money taken at the counter, so the app never deletes one by itself.
class FailedSalesSheet extends StatelessWidget {
  const FailedSalesSheet({super.key, this.formatAmount = amountText});

  /// How the amount of a sale is written. It is the shop's currency format; a test gives its own, because that format needs the providers of the whole app.
  final String Function(BuildContext context, double amount) formatAmount;

  static String amountText(BuildContext context, double amount) => PriceConverter.convertPrice(context, amount);

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (BuildContext sheetContext) => const FailedSalesSheet(),
      );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSize),
        child: Consumer<OfflineSalesController>(
          builder: (BuildContext context, OfflineSalesController offline, _) {
            final List<PendingPosOrder> sales = offline.salesNeedingAttention;

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(getTranslated('sales_not_sent', context) ?? '', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                Text(getTranslated('sales_not_sent_explained', context) ?? '', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                if (sales.isNotEmpty)
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: sales.length,
                      separatorBuilder: (BuildContext context, int index) => const Divider(),
                      itemBuilder: (BuildContext context, int index) => _FailedSaleTile(order: sales[index], formatAmount: formatAmount),
                    ),
                  )
                // A retry gives a failed sale its attempts back, so the list is empty while the sales are still unsent: the sheet says how many wait, and never that everything is synced.
                else if (offline.hasPending)
                  Text('${getTranslated('unsynced_sales', context)}: ${offline.pendingCount}', style: robotoMedium),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(getTranslated('close', context) ?? '')),
                    if (sales.isNotEmpty)
                      FilledButton(
                        onPressed: offline.isOnline && !offline.isSyncing ? () => offline.failedCount > 0 ? offline.retryFailedSales() : offline.syncPending() : null,
                        child: Text(getTranslated('retry', context) ?? ''),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FailedSaleTile extends StatelessWidget {
  const _FailedSaleTile({required this.order, required this.formatAmount});

  final PendingPosOrder order;
  final String Function(BuildContext context, double amount) formatAmount;

  @override
  Widget build(BuildContext context) {
    final String? reason = order.lastError == OfflineSalesController.refusedWithoutReason ? getTranslated('something_went_wrong', context) : order.lastError;

    // The row offers what this person may do with the sale and nothing that would refuse them. Retry is offered below the list
    // for all of them, because a sale the server would now accept must still be sendable (K-06/K-12).
    final OfflineSalesController offline = Provider.of<OfflineSalesController>(context, listen: false);
    final SaleRemoval removal = offline.removalOf(order);
    final List<String> lines = <String>[
      order.createdAt.toLocal().toString().substring(0, 16),
      if (offline.isOverdue(order)) '${getTranslated('days_waited', context)}: ${offline.daysWaited(order)}',
      if (reason != null && reason.isNotEmpty) '${getTranslated('reason', context)}: $reason',
      if (removal == SaleRemoval.none) getTranslated(offline.isOverdue(order) ? 'sale_overdue_explained' : 'sale_of_another_person_explained', context) ?? '',
    ];

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text('${order.customerName} · ${formatAmount(context, order.orderAmount)}', style: robotoMedium),
      subtitle: Text(
        lines.join('\n'),
        style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
      ),
      isThreeLine: lines.length > 1,
      trailing: switch (removal) {
        SaleRemoval.byWhoTookIt => IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: getTranslated('remove_sale', context),
            onPressed: () => _confirmRemoval(context),
          ),
        SaleRemoval.writtenOff => IconButton(
            icon: const Icon(Icons.assignment_late_outlined),
            tooltip: getTranslated('write_off_sale', context),
            onPressed: offline.isOnline ? () => _writeOff(context) : null,
          ),
        SaleRemoval.none => Tooltip(
            message: getTranslated('sale_overdue', context) ?? '',
            child: Icon(Icons.schedule_rounded, color: Theme.of(context).hintColor),
          ),
      },
    );
  }

  Future<void> _writeOff(BuildContext context) async {
    final OfflineSalesController offline = Provider.of<OfflineSalesController>(context, listen: false);
    final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(context);
    final String amount = formatAmount(context, order.orderAmount);
    final String recorded = getTranslated('sale_had_been_recorded', context) ?? '';
    final String refused = getTranslated('sale_was_not_written_off', context) ?? '';

    final String? reason = await showDialog<String>(context: context, builder: (BuildContext _) => const WriteOffSaleDialog());
    if (reason == null) {
      return;
    }

    final WriteOffAnswer answer = await offline.writeOff(order.id, reason: reason, amountAsShown: amount);
    if (answer != WriteOffAnswer.writtenOff) {
      messenger?.showSnackBar(SnackBar(content: Text(answer == WriteOffAnswer.recorded ? recorded : refused)));
    }
  }

  Future<void> _confirmRemoval(BuildContext context) async {
    final OfflineSalesController offline = Provider.of<OfflineSalesController>(context, listen: false);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(getTranslated('remove_sale', dialogContext) ?? ''),
        content: Text(getTranslated('remove_sale_confirmation', dialogContext) ?? ''),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(getTranslated('no', dialogContext) ?? '')),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(getTranslated('yes', dialogContext) ?? '')),
        ],
      ),
    );

    if (confirmed == true) {
      await offline.remove(order.id);
    }
  }
}
