import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/helper/date_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/refund/controllers/refund_controller.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/screens/add_product_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_status_widget.dart';


class ChangeLogWidget extends StatelessWidget {
  final String paidBy;
  const ChangeLogWidget({super.key, required this.paidBy});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('change_log', context),),
      body: Consumer<RefundController>(
        builder: (context, refundReq, _) {
          if (refundReq.refundDetailsModel == null) return const LavkooBonesWidget(height: 110, count: 4);

          final request = refundReq.refundDetailsModel!.refundRequest?.firstOrNull;
          final steps = request?.refundStatus ?? [];

          return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
            LavkooCardWidget(
              margin: const EdgeInsets.only(bottom: 12),
              child: Column(children: [
                if (request?.createdAt != null)
                  LavkooFactWidget(name: getTranslated('refund_requested_on', context)!, value: DateConverter.localDateToIsoStringDate(DateTime.parse(request!.createdAt!))),
                LavkooFactWidget(name: getTranslated('paid_by', context)!, value: getTranslated(paidBy, context) ?? paidBy.replaceAll('_', ' ').capitalize()),
              ]),
            ),
            if (steps.isEmpty)
              const Padding(padding: EdgeInsets.only(top: 40), child: NoDataScreen(title: 'refund_no_change_yet', scene: LavkooScene.hourglass, padding: EdgeInsets.zero))
            else
              LavkooCardWidget(
                child: Column(children: [
                  for (final (int index, step) in steps.indexed)
                    _StepWidget(status: step.status ?? '', by: step.changeBy, reason: step.message, at: step.createdAt, isLast: index == steps.length - 1),
                ]),
              ),
          ]);
        }
      ),
    );
  }
}

class _StepWidget extends StatelessWidget {
  const _StepWidget({required this.status, required this.by, required this.reason, required this.at, required this.isLast});

  final String status;
  final String? by;
  final String? reason;
  final String? at;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet = robotoRegular.copyWith(fontSize: 13, height: 1.6, color: palette.mutedText);

    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Column(children: [
          Container(
            width: 14, height: 14,
            margin: const EdgeInsets.only(top: 5),
            decoration: BoxDecoration(shape: BoxShape.circle, color: RefundStatusWidget.colorOf(context, status)),
          ),
          if (!isLast) Expanded(child: Container(width: 2, margin: const EdgeInsets.symmetric(vertical: 4), color: palette.border)),
        ]),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(getTranslated(status, context) ?? status, style: robotoBold.copyWith(fontSize: 15, color: palette.text)),
              if (at != null) Text(DateConverter.isoStringToLocalDateAndTime(at!), style: quiet),
              if (by?.isNotEmpty ?? false) Text('${getTranslated('updated_by', context)}: ${getTranslated(by, context)}', style: quiet),
              if (reason?.isNotEmpty ?? false) Text('${getTranslated('reason', context)}: $reason', style: quiet.copyWith(color: palette.text)),
            ]),
          ),
        ),
      ]),
    );
  }
}
