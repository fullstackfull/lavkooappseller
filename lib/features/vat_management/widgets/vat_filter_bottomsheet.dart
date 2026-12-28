import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_leaves_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/controllers/refund_controller.dart';
import 'package:syriacosmeticsmanger/features/vat_management/controllers/vat_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Chooses the days a report or a list of returns is about: the two leaves of a calendar, and nothing is
/// read before the button says so.
class VatFilterBottomSheet extends StatefulWidget {
  final bool formRefund;
  const VatFilterBottomSheet({super.key, this.formRefund = false});

  @override
  State<VatFilterBottomSheet> createState() => _VatFilterBottomSheetState();
}

class _VatFilterBottomSheetState extends State<VatFilterBottomSheet> {
  String? _fault;

  @override
  Widget build(BuildContext context) {
    return Consumer2<VatController, RefundController>(
        builder: (BuildContext context, VatController tax,
            RefundController refunds, _) {
      final DateTime? from = tax.startDate;
      final DateTime? to = tax.endDate;

      return LavkooSheetWidget(
        title: getTranslated('filter_date', context)!,
        actions: <Widget>[
          if (from != null || to != null)
            OutlinedButton(
              onPressed: () => _reset(context, tax, refunds),
              child: Text(getTranslated('reset', context)!),
            ),
          LavkooBusyButtonWidget(
            isBusy: widget.formRefund ? refunds.isLoading : tax.isLoading ?? false,
            onPressed: () => _filter(context, tax),
            text: getTranslated('filter', context)!,
          ),
        ],
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              LavkooLeavesWidget(
                from: from,
                to: to,
                onFrom: () => _pick('start', context, tax),
                onTo: () => _pick('end', context, tax),
              ),
              if (_fault != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(getTranslated(_fault!, context)!,
                      style: LavkooType.label
                          .copyWith(color: LavkooPalette.of(context).error)),
                ),
            ]),
      );
    });
  }

  void _pick(String which, BuildContext context, VatController tax) {
    setState(() => _fault = null);
    tax.selectDate(which, context);
  }

  Future<void> _reset(BuildContext context, VatController tax,
      RefundController refunds) async {
    tax.resetReviewData();
    await (widget.formRefund
        ? refunds.getRefundList(context, isReload: true)
        : tax.getVatReportList(1));
    if (context.mounted) Navigator.of(context).pop();
  }

  Future<void> _filter(BuildContext context, VatController tax) async {
    final DateTime? from = tax.startDate;
    final DateTime? to = tax.endDate;
    final String? fault = _faultOf(from, to);
    if (fault != null) {
      setState(() => _fault = fault);
      return;
    }

    if (widget.formRefund) {
      await context.read<RefundController>().getRefundList(context,
          type: 'custom_date',
          startDate: '$from',
          endDate: '$to',
          isReload: true);
    } else {
      await tax.getVatReportList(1, startDate: '$from', endDate: '$to');
      tax.setFilterActive(true);
    }
    if (context.mounted) Navigator.of(context).pop();
  }

  static String? _faultOf(DateTime? from, DateTime? to) {
    if (from == null || to == null) return 'select_start_and_end_time';
    if (to.isBefore(from)) return 'end_date_should_not_before_start_date';

    return null;
  }
}
