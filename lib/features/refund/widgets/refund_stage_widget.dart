import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_journey_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_details_model.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart';
import 'package:syriacosmeticsmanger/features/refund/enums/refund_stand_enum.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/change_log_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The head of a request: what is asked back and how far it has come. Its whole history lies one touch
/// away.
class RefundStageWidget extends StatelessWidget {
  const RefundStageWidget(
      {super.key, required this.refund, required this.details});

  final RefundModel refund;
  final RefundDetailsModel details;

  @override
  Widget build(BuildContext context) {
    final RefundStand stand =
        RefundStand.of(details.requestOf(refund.id)?.status ?? refund.status);

    return LavkooStageWidget(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      buttons: <Widget>[
        LavkooRoundButtonWidget(
          icon: Icons.history_rounded,
          label: getTranslated('change_log', context)!,
          size: LavkooShape.touch,
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                  builder: (_) => ChangeLogWidget(
                      refundId: refund.id,
                      paidBy: refund.order?.paymentMethod ?? ''))),
        ),
      ],
      child: Builder(
        builder: (BuildContext context) {
          final LavkooPalette palette = LavkooPalette.of(context);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('${getTranslated('refund_id', context)} ${refund.id}',
                  style: LavkooType.note.copyWith(color: palette.mutedText)),
              const SizedBox(height: 2),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: LavkooFigureText(
                      PriceConverter.convertPrice(
                          context, details.refundAmount ?? refund.amount ?? 0),
                      size: 46,
                      color: palette.text),
                ),
              ),
              Text(
                  '${getTranslated('refund_requested_on', context)} '
                  '${DayNames.dayAndHour(context, refund.createdAt)}',
                  style: LavkooType.note.copyWith(color: palette.secondText)),
              const SizedBox(height: 22),
              LavkooJourneyWidget(
                at: switch (stand) {
                  RefundStand.approved => 1,
                  RefundStand.refunded => 2,
                  _ => 0,
                },
                left: stand == RefundStand.rejected
                    ? _step(context, stand.mark.icon, stand.word)
                    : null,
                steps: <LavkooStep>[
                  _step(context, Icons.mail_outline_rounded, 'refund_is_asked'),
                  _step(context, Icons.check_rounded, 'approved'),
                  _step(context, Icons.payments_outlined, 'refunded'),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  LavkooStep _step(BuildContext context, IconData icon, String word) =>
      LavkooStep(icon: icon, name: getTranslated(word, context)!);
}
