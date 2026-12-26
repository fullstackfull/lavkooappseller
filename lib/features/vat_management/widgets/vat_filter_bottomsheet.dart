import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/controllers/refund_controller.dart';
import 'package:syriacosmeticsmanger/features/vat_management/controllers/vat_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pick_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

class VatFilterBottomSheet extends StatelessWidget {
  final bool formRefund;
  const VatFilterBottomSheet({super.key, this.formRefund = false});

  @override
  Widget build(BuildContext context) {
    return Consumer2<VatController, RefundController>(builder: (context, vatController, refundController, _) {
      final DateTime? from = vatController.startDate;
      final DateTime? to = vatController.endDate;

      return LavkooSheetWidget(
        title: getTranslated('filter_date', context)!,
        actions: [
          if (from != null || to != null)
            CustomButtonWidget(
              btnTxt: getTranslated('reset', context),
              backgroundColor: LavkooPalette.of(context).surfaceAlt,
              fontColor: LavkooPalette.of(context).text,
              onTap: () async {
                vatController.resetReviewData();
                await vatController.getVatReportList(1);
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
          CustomButtonWidget(
            btnTxt: getTranslated('filter', context),
            isLoading: formRefund ? refundController.isLoading : vatController.isLoading ?? false,
            onTap: () => _filter(context, vatController),
          ),
        ],
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: LavkooFieldWidget(
              name: getTranslated('start_date', context)!,
              margin: EdgeInsets.zero,
              child: LavkooPickWidget(
                hint: getTranslated('select_date', context)!,
                value: from == null ? null : DayNames.day(context, from),
                onTap: () => vatController.selectDate('start', context),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: LavkooFieldWidget(
              name: getTranslated('end_date', context)!,
              margin: EdgeInsets.zero,
              child: LavkooPickWidget(
                hint: getTranslated('select_date', context)!,
                value: to == null ? null : DayNames.day(context, to),
                onTap: () => vatController.selectDate('end', context),
              ),
            ),
          ),
        ]),
      );
    });
  }

  Future<void> _filter(BuildContext context, VatController vatController) async {
    final DateTime? from = vatController.startDate;
    final DateTime? to = vatController.endDate;

    if ((from == null) != (to == null)) {
      showCustomToast(
          message: getTranslated('select_start_and_end_time', context)!, context: context, isSuccess: false);
    } else if (from != null && to != null && !isEndDateValid(from, to)) {
      showCustomToast(
          message: getTranslated('end_date_should_not_before_start_date', context)!,
          context: context,
          isSuccess: false);
    } else if (formRefund) {
      await Provider.of<RefundController>(context, listen: false).getRefundList(context,
          type: 'custom_date', startDate: from.toString(), endDate: to.toString(), isReload: true);
      Navigator.of(Get.context!).pop();
    } else {
      await vatController.getVatReportList(1, startDate: from.toString(), endDate: to.toString());
      vatController.setFilterActive(true);
      if (context.mounted) Navigator.of(context).pop();
    }
  }

  bool isEndDateValid(DateTime startDate, DateTime endDate) {
    return endDate.isAfter(startDate) || endDate.isAtSameMomentAs(startDate);
  }


}