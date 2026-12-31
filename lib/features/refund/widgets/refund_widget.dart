import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_swipe_row_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_facts.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart';
import 'package:syriacosmeticsmanger/features/refund/enums/refund_stand_enum.dart';
import 'package:syriacosmeticsmanger/features/refund/screens/refund_details_screen.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_decision_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_letter_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_stand_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A request in the list. One that waits is the letter of its customer with what it asks for; one that was
/// decided is a quiet line.
class RefundWidget extends StatelessWidget {
  const RefundWidget({super.key, required this.refundModel});

  final RefundModel refundModel;

  /// Under this name the list keeps which of the two ways were already swiped.
  static const String list = 'refunds';

  @override
  Widget build(BuildContext context) => refundModel.stand == RefundStand.waiting
      ? _Waiting(refund: refundModel)
      : _Decided(refund: refundModel);
}

void _open(BuildContext context, RefundModel refund) => Navigator.push(
    context,
    MaterialPageRoute<void>(
        builder: (_) => RefundDetailsScreen(
              refundModel: refund,
              orderDetailsId: refund.orderDetailsId,
              variation: refund.orderDetails?.variant,
            )));

class _Waiting extends StatelessWidget {
  const _Waiting({required this.refund});

  final RefundModel refund;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool canBeAnswered = refund.customer != null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: LavkooSwipeRowWidget(
        list: RefundWidget.list,
        corner: LavkooShape.card,
        towardsEnd: !canBeAnswered
            ? null
            : LavkooSwipeAct(
                icon: Icons.check_rounded,
                label: getTranslated('approve', context)!,
                onDone: () =>
                    RefundDecisionSheetWidget.approve(context, refund),
              ),
        towardsStart: !canBeAnswered
            ? null
            : LavkooSwipeAct(
                icon: Icons.close_rounded,
                label: getTranslated('reject', context)!,
                isForward: false,
                onDone: () => RefundDecisionSheetWidget.reject(context, refund),
              ),
        child: LavkooPaperWidget(
          onTap: () => _open(context, refund),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              RefundLetterWidget(refund: refund),
              const SizedBox(height: 14),
              Row(children: <Widget>[
                LavkooPhotoWidget.arched(url: refund.goodsPhoto, size: 52),
                const SizedBox(width: 12),
                Expanded(
                  child: LavkooFairLineWidget(
                    words: Text(refund.product?.name ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: LavkooType.note
                            .copyWith(height: 1.4, color: palette.secondText)),
                    figure: LavkooFigureText(
                        PriceConverter.convertPrice(context, refund.amount),
                        size: 24,
                        color: palette.text),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

class _Decided extends StatelessWidget {
  const _Decided({required this.refund});

  final RefundModel refund;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPaperWidget(
      corner: 20,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 6),
      padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 14, 10),
      onTap: () => _open(context, refund),
      child: Row(children: <Widget>[
        LavkooPhotoWidget.arched(url: refund.goodsPhoto, size: 48),
        const SizedBox(width: 12),
        Expanded(
          child: Column(children: <Widget>[
            LavkooFairLineWidget(
              words: Text(
                  refund.customerName ??
                      getTranslated(
                          refund.isOfAGuest
                              ? 'guest_customer'
                              : 'customer_not_available',
                          context)!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LavkooType.label
                      .copyWith(fontSize: 14.5, color: palette.text)),
              figure: LavkooFigureText(
                  PriceConverter.convertPrice(context, refund.amount),
                  size: 17),
            ),
            const SizedBox(height: 3),
            LavkooFairLineWidget(
              words: Text(DayNames.day(context, refund.createdAt),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LavkooType.small.copyWith(
                      fontWeight: FontWeight.w500, color: palette.mutedText)),
              figure: RefundStandWidget(stand: refund.stand),
            ),
          ]),
        ),
      ]),
    );
  }
}
