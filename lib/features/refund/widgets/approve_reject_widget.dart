import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_details_model.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart';
import 'package:syriacosmeticsmanger/features/refund/enums/refund_stand_enum.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_decision_sheet_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Over the thumb: the shop's answer to a request, for as long as it is the shop's to give. It may still
/// think otherwise, until the platform has decided.
class ApprovedAndRejectWidget extends StatelessWidget {
  const ApprovedAndRejectWidget(
      {super.key, required this.refund, required this.details});

  final RefundModel refund;
  final RefundDetailsModel details;

  @override
  Widget build(BuildContext context) {
    final RefundRequest? request = details.refundRequest?.firstOrNull;
    final bool hasThePlatformDecided =
        request?.refundStatus?.lastOrNull?.changeBy == 'admin';
    if (hasThePlatformDecided) return const SizedBox.shrink();
    final RefundStand stand =
        RefundStand.of(request?.status ?? refund.status);

    if (refund.customer == null) {
      return LavkooBottomBarWidget(children: <Widget>[
        LavkooNoticeWidget(
          icon: Icons.person_off_outlined,
          margin: EdgeInsets.zero,
          child: Text(getTranslated(
              'customer_account_was_deleted_you_cant_update_status',
              context)!),
        ),
      ]);
    }

    return LavkooBottomBarWidget(children: <Widget>[
      if (stand != RefundStand.rejected)
        LavkooGraveButtonWidget(
          text: getTranslated('reject', context)!,
          onPressed: () => RefundDecisionSheetWidget.reject(context, refund),
        ),
      if (stand != RefundStand.approved)
        FilledButton.icon(
          onPressed: () => RefundDecisionSheetWidget.approve(context, refund),
          icon: const Icon(Icons.check_rounded, size: 20),
          label: Text(getTranslated('approve', context)!),
        ),
    ]);
  }
}
