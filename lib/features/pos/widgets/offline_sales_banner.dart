import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/offline_sales_controller.dart';
import 'package:syriacosmeticsmanger/features/pos/widgets/failed_sales_sheet.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Shows how many sales are waiting to reach the server, with a manual retry.
///
/// Without it an outage is invisible to the cashier: they would have no way to
/// know whether a sale was recorded, which is exactly the uncertainty that made
/// the old crash-on-failure behaviour so costly.
class OfflineSalesBanner extends StatelessWidget {
  const OfflineSalesBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final OfflineSalesController offline = context.watch<OfflineSalesController>();
    final bool isCalm = !offline.hasPending && offline.isOnline;

    return LavkooGrowWidget(
      child: isCalm ? const SizedBox(width: double.infinity) : _slip(context, offline),
    );
  }

  Widget _slip(BuildContext context, OfflineSalesController offline) {
    final List<String> more = <String>[
      if (!offline.isOnline) getTranslated('sales_are_kept_until_the_connection', context)!,
      if (offline.failedCount > 0) '${getTranslated('sales_not_sent', context)}: ${offline.failedCount}',
      if (offline.overdueSales.isNotEmpty) '${getTranslated('sales_waiting_too_long', context)}: ${offline.overdueSales.length}',
    ];

    return LavkooNoticeWidget(
      icon: offline.isOnline ? Icons.cloud_upload_rounded : Icons.cloud_off_rounded,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      title: offline.hasPending
          ? '${getTranslated('unsynced_sales', context)}: ${offline.pendingCount}'
          : getTranslated('working_offline', context),
      action: offline.hasPending ? _ways(context, offline) : null,
      child: more.isEmpty ? const SizedBox.shrink() : Text(more.join('\n')),
    );
  }

  Widget _ways(BuildContext context, OfflineSalesController offline) => Row(
        spacing: 8,
        children: <Widget>[
          if (offline.salesNeedingAttention.isNotEmpty)
            OutlinedButton(
              onPressed: () => FailedSalesSheet.show(context),
              child: Text(getTranslated('details', context)!),
            ),
          if (offline.isSyncing)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: LavkooBusyMarkWidget(color: LavkooPalette.of(context).warning),
            )
          else
            TextButton(
              onPressed: FailedSalesSheet.retryOf(offline),
              child: Text(getTranslated('retry', context)!),
            ),
        ],
      );
}
