import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bubble_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_photos.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/refund/controllers/refund_controller.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_details_model.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_decision_sheet_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/served_words.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What the customer asks for beside their money back: another one in its place, and a second look at the shop's answer.
class RefundAskedWidget extends StatelessWidget {
  const RefundAskedWidget(
      {super.key, required this.refund, required this.details});

  final RefundModel refund;
  final RefundDetailsModel details;

  @override
  Widget build(BuildContext context) {
    final RefundRequest? request = details.requestOf(refund.id);
    final SecondLook? look = details.secondLookAt(refund.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (request != null && request.isExchange)
          _Exchange(refund: refund, request: request),
        if (look != null) _SecondLook(refund: refund, look: look),
      ],
    );
  }
}

class _Exchange extends StatelessWidget {
  const _Exchange({required this.refund, required this.request});

  final RefundModel refund;
  final RefundRequest request;

  @override
  Widget build(BuildContext context) {
    final int? order = request.exchangeOrderId;
    final String variant = request.wantedVariant ?? '';

    return LavkooNoticeWidget(
      icon: Icons.swap_horiz_rounded,
      color: LavkooPalette.of(context).accent,
      title: getTranslated('customer_wants_another_one', context),
      action: order == null && request.status == 'approved'
          ? FilledButton(
              onPressed: () => _send(context),
              child: Text(getTranslated('send_the_other_one', context)!))
          : null,
      child: Text(<String>[
        if (variant.isNotEmpty) ServedWords.ofKind(variant, context),
        order != null
            ? '${getTranslated('sent_with_order', context)} $order'
            : getTranslated(
                request.status == 'approved'
                    ? 'sending_it_costs_the_customer_nothing'
                    : 'approve_it_and_send_the_other_one',
                context)!,
      ].join('\n')),
    );
  }

  void _send(BuildContext context) => showLavkooSheet<void>(
        context,
        (_) => LavkooDeedSheetWidget(
          title: getTranslated('send_the_other_one', context)!,
          action: getTranslated('send', context)!,
          strip: LavkooStrip.parcelPack,
          done: getTranslated('the_other_one_is_an_order_now', context)!,
          refused: getTranslated('request_did_not_change', context)!,
          onDeed: () => context.read<RefundController>().sendAnother(refund.id),
          about: (_, __) => Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: RefundInShortWidget(refund: refund)),
          child: Text(
              getTranslated('sending_it_costs_the_customer_nothing', context)!),
        ),
      );
}

class _SecondLook extends StatelessWidget {
  const _SecondLook({required this.refund, required this.look});

  final RefundModel refund;
  final SecondLook look;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            LavkooNoticeWidget(
              icon: Icons.gavel_rounded,
              title: getTranslated('the_platform_looks_again', context),
              action: look.mayAnswer
                  ? FilledButton(
                      onPressed: () => showLavkooSheet<void>(
                          context, (_) => _AnswerSheet(refund: refund)),
                      child: Text(getTranslated('say_your_side', context)!))
                  : null,
              child: Text(look.mayAnswer
                  ? '${getTranslated('answer_before', context)} ${DayNames.dayAndHour(context, look.answerUntil)}'
                  : getTranslated(
                      look.isOpen
                          ? 'the_platform_decides_this_one'
                          : 'the_platform_has_decided',
                      context)!),
            ),
            if (look.message case final String message)
              LavkooBubbleWidget(
                isMine: false,
                when: getTranslated('customer', context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    LavkooNameText(message),
                    if (look.photos.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 10),
                      Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
                        for (final (int index, String photo)
                            in look.photos.indexed)
                          LavkooPressWidget(
                            onTap: () => showLavkooPhotos(context, look.photos,
                                at: index),
                            child: LavkooPhotoWidget.arched(
                              url: photo,
                              size: 76,
                              label:
                                  '${getTranslated('photo', context)} ${index + 1} / ${look.photos.length}',
                            ),
                          ),
                      ]),
                    ],
                  ],
                ),
              ),
            if (look.shopAnswer case final String answer) ...<Widget>[
              const SizedBox(height: 12),
              LavkooBubbleWidget(
                  isMine: true,
                  when: getTranslated('your_side_of_it', context),
                  child: LavkooNameText(answer)),
            ],
          ],
        ),
      );
}

class _AnswerSheet extends StatefulWidget {
  const _AnswerSheet({required this.refund});

  final RefundModel refund;

  @override
  State<_AnswerSheet> createState() => _AnswerSheetState();
}

class _AnswerSheetState extends State<_AnswerSheet> {
  final TextEditingController _word = TextEditingController();
  final GlobalKey<FormState> _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _word.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LavkooDeedSheetWidget(
        title: getTranslated('say_your_side', context)!,
        action: getTranslated('send', context)!,
        strip: LavkooStrip.parcelPack,
        done: getTranslated('the_platform_reads_your_side', context)!,
        refused: getTranslated('request_did_not_change', context)!,
        mayGo: () => _form.currentState!.validate(),
        onDeed: () => context
            .read<RefundController>()
            .answerSecondLook(widget.refund.id, _word.text.trim()),
        about: (_, __) => Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: RefundInShortWidget(refund: widget.refund)),
        child: Form(
          key: _form,
          child: LavkooFieldWidget(
            name: getTranslated('your_side_of_it', context)!,
            isRequired: true,
            margin: EdgeInsets.zero,
            child: TextFormField(
              controller: _word,
              minLines: 3,
              maxLines: 6,
              maxLength: 2000,
              textCapitalization: TextCapitalization.sentences,
              validator: (String? said) => (said?.trim().isNotEmpty ?? false)
                  ? null
                  : getTranslated('note_required', context),
            ),
          ),
        ),
      );
}
