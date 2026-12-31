import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_history_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/controllers/refund_controller.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_details_model.dart';
import 'package:syriacosmeticsmanger/features/refund/enums/refund_stand_enum.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_pricing_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Every step a request has taken, who took it and what they wrote, down to where it stands now.
class ChangeLogWidget extends StatelessWidget {
  const ChangeLogWidget({super.key, required this.paidBy, this.refundId});

  final int? refundId;

  final String paidBy;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: CustomAppBarWidget(title: getTranslated('change_log', context)),
        body: Consumer<RefundController>(
          builder: (BuildContext context, RefundController refunds, _) {
            final RefundDetailsModel? details = refunds.refundDetailsModel;
            if (details == null) {
              return const LavkooBonesWidget(
                  of: LavkooBones.row,
                  count: 5,
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 0));
            }
            final RefundRequest? request = details.requestOf(refundId);
            final List<RefundStatus> steps =
                request?.refundStatus ?? const <RefundStatus>[];

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: <Widget>[
                LavkooHistoryWidget(happenings: <LavkooHappening>[
                  if (request != null) _asked(context, request, steps.isEmpty),
                  for (final RefundStatus step in steps)
                    _step(context, step, isLast: step == steps.last),
                ]),
                if (steps.isEmpty)
                  LavkooEmptyWidget(
                    scene: LavkooScene.hourglass,
                    title: getTranslated('refund_no_change_yet', context)!,
                  ),
              ],
            );
          },
        ),
      );

  LavkooHappening _asked(
          BuildContext context, RefundRequest request, bool isLast) =>
      LavkooHappening(
        name: getTranslated('refund_is_asked', context)!,
        when: DayNames.dayAndHour(context, request.createdAt),
        note: <String>[
          if (paidBy.isNotEmpty)
            '${getTranslated('paid_by', context)}: ${paymentMethodName(context, paidBy)}',
          if (request.refundReason?.trim().isNotEmpty ?? false)
            '${getTranslated('reason', context)}: ${request.refundReason!.trim()}',
        ].join('\n'),
        icon: Icons.mail_outline_rounded,
        happened: isLast ? LavkooHappened.last : LavkooHappened.once,
      );

  LavkooHappening _step(BuildContext context, RefundStatus step,
      {required bool isLast}) {
    final RefundStand stand = RefundStand.of(step.status);
    final String by = step.changeBy ?? '';
    final String words = step.message?.trim() ?? '';

    return LavkooHappening(
      name: getTranslated(stand.word, context)!,
      when: DayNames.dayAndHour(context, step.createdAt),
      note: <String>[
        if (by.isNotEmpty)
          '${getTranslated('updated_by', context)}: ${getTranslated(by, context) ?? by}',
        if (words.isNotEmpty) words,
      ].join('\n'),
      icon: switch (stand) {
        RefundStand.rejected => Icons.close_rounded,
        RefundStand.refunded => Icons.payments_outlined,
        RefundStand.waiting => Icons.hourglass_empty_rounded,
        RefundStand.approved => Icons.check_rounded,
      },
      happened: stand == RefundStand.rejected
          ? LavkooHappened.wrong
          : isLast
              ? LavkooHappened.last
              : LavkooHappened.once,
    );
  }
}
