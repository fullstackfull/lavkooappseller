import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/amounts_in_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/refund/controllers/refund_controller.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_facts.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart';
import 'package:syriacosmeticsmanger/features/refund/enums/refund_stand_enum.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Asks before the shop answers a request: it may say something to an approval, and has to give a reason
/// for a refusal. The amount and the goods stay in sight.
class RefundDecisionSheetWidget extends StatefulWidget {
  const RefundDecisionSheetWidget(
      {super.key, required this.refund, required this.isApproval});

  final RefundModel refund;
  final bool isApproval;

  static Future<void> approve(BuildContext context, RefundModel refund) =>
      _show(context, refund, isApproval: true);

  static Future<void> reject(BuildContext context, RefundModel refund) =>
      _show(context, refund, isApproval: false);

  static Future<void> _show(BuildContext context, RefundModel refund,
          {required bool isApproval}) =>
      showLavkooSheet<void>(
          context,
          (_) => RefundDecisionSheetWidget(
              refund: refund, isApproval: isApproval));

  @override
  State<RefundDecisionSheetWidget> createState() =>
      _RefundDecisionSheetWidgetState();
}

class _RefundDecisionSheetWidgetState extends State<RefundDecisionSheetWidget> {
  final TextEditingController noteController = TextEditingController();
  final GlobalKey<FormState> _form = GlobalKey<FormState>();

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  Future<String?> _send() {
    final RefundStand decision =
        widget.isApproval ? RefundStand.approved : RefundStand.rejected;

    return context.read<RefundController>().updateRefundStatus(
        context, widget.refund.id, decision.word, noteController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final bool isApproval = widget.isApproval;

    return LavkooDeedSheetWidget(
      title: getTranslated(
          isApproval
              ? 'are_you_sure_want_to_approve'
              : 'are_you_sure_want_to_reject',
          context)!,
      action: getTranslated(isApproval ? 'approve' : 'reject', context)!,
      icon: isApproval ? Icons.check_rounded : null,
      isGrave: !isApproval,
      strip: LavkooStrip.parcelPack,
      done: getTranslated('successfully_updated_refund_status', context)!,
      refused: getTranslated('request_did_not_change', context)!,
      mayGo: () => _form.currentState!.validate(),
      onDeed: _send,
      about: (_, __) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: RefundInShortWidget(refund: widget.refund),
      ),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
                getTranslated(
                    isApproval
                        ? 'what_follows_an_approval'
                        : 'what_follows_a_rejection',
                    context)!,
                style: LavkooType.words(15, FontWeight.w500,
                        LavkooPalette.of(context).secondText)
                    .copyWith(height: 1.6)),
            const SizedBox(height: 18),
            LavkooFieldWidget(
              name: getTranslated(isApproval ? 'note' : 'reason', context)!,
              isRequired: !isApproval,
              margin: EdgeInsets.zero,
              child: TextFormField(
                controller: noteController,
                minLines: 2,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                decoration: InputDecoration(
                    hintText: isApproval
                        ? getTranslated('note_optional', context)
                        : null),
                validator: (String? note) =>
                    isApproval || (note?.trim().isNotEmpty ?? false)
                        ? null
                        : getTranslated('note_required', context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What is sent back and what is asked for it.
class RefundInShortWidget extends StatelessWidget {
  const RefundInShortWidget({super.key, required this.refund});

  final RefundModel refund;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return AmountsInWidget(
      currencyCode: refund.order?.currencyCode,
      child: Row(children: <Widget>[
        LavkooPhotoWidget.arched(url: refund.goodsPhoto, size: 64),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Builder(
                builder: (BuildContext context) => LavkooFigureText(
                    PriceConverter.convertPrice(context, refund.amount),
                    size: 26,
                    color: palette.text),
              ),
              const SizedBox(height: 2),
              Text(refund.product?.name ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: LavkooType.note
                      .copyWith(height: 1.45, color: palette.secondText)),
            ],
          ),
        ),
      ]),
    );
  }
}
