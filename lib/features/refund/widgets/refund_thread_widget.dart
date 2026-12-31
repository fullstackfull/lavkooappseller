import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bubble_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_photos.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_details_model.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_facts.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart';
import 'package:syriacosmeticsmanger/features/refund/widgets/refund_contact_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What was written about a request: the customer's own words with the photographs they sent, and what the
/// shop and the platform answered.
class RefundThreadWidget extends StatelessWidget {
  const RefundThreadWidget(
      {super.key, required this.refund, required this.details});

  final RefundModel refund;
  final RefundDetailsModel details;

  @override
  Widget build(BuildContext context) {
    final List<RefundStatus> answers = <RefundStatus>[
      for (final RefundStatus answer
          in details.requestOf(refund.id)?.refundStatus ??
              const <RefundStatus>[])
        if (answer.message?.trim().isNotEmpty ?? false) answer,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (refund.isOfAGuest)
          RefundContactWidget(
              name: getTranslated('guest_customer', context)!, image: null)
        else if (refund.customer == null)
          LavkooNoticeWidget(
            icon: Icons.person_off_outlined,
            margin: EdgeInsets.zero,
            child: Text(getTranslated('customer_not_available', context)!),
          )
        else
          Semantics(
            label: getTranslated('customer_information', context),
            child: RefundContactWidget(
              name: refund.customerName ?? '',
              image: refund.customer!.imageFullUrl?.path,
              phone: refund.canBeReached ? refund.customer!.phone : null,
              email: refund.canBeReached ? refund.customer!.email : null,
            ),
          ),
        const SizedBox(height: 12),
        if (refund.reasonGiven.isNotEmpty || refund.photos.isNotEmpty)
          LavkooBubbleWidget(
            isMine: false,
            when: getTranslated('refund_reason', context),
            child: _Letter(refund: refund),
          ),
        for (final RefundStatus answer in answers) ...<Widget>[
          const SizedBox(height: 12),
          _Answer(answer: answer),
        ],
      ],
    );
  }
}

class _Letter extends StatelessWidget {
  const _Letter({required this.refund});

  final RefundModel refund;

  @override
  Widget build(BuildContext context) {
    final List<String> photos = refund.photos;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (refund.reasonGiven.isNotEmpty)
          LavkooNameText(refund.reasonGiven,
              style: LavkooType.words(
                      15.5, FontWeight.w500, LavkooPalette.of(context).text)
                  .copyWith(height: 1.6)),
        if (photos.isNotEmpty) ...<Widget>[
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: <Widget>[
            for (final (int index, String photo) in photos.indexed)
              LavkooPressWidget(
                onTap: () => showLavkooPhotos(context, photos, at: index),
                child: LavkooPhotoWidget.arched(
                  url: photo,
                  size: 76,
                  label:
                      '${getTranslated('photo', context)} ${index + 1} / ${photos.length}',
                ),
              ),
          ]),
        ],
      ],
    );
  }
}

/// What the shop answered stands on its own side, what the platform answered bears its name.
class _Answer extends StatelessWidget {
  const _Answer({required this.answer});

  final RefundStatus answer;

  @override
  Widget build(BuildContext context) {
    final bool isMine = answer.changeBy == 'seller';
    final String decision = getTranslated(answer.status ?? '', context) ?? '';

    return LavkooBubbleWidget(
      isMine: isMine,
      when: '$decision   ${DayNames.dayAndHour(context, answer.createdAt)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (!isMine)
            Text(
                getTranslated(answer.changeBy ?? '', context) ??
                    answer.changeBy ??
                    '',
                style: LavkooType.small
                    .copyWith(color: LavkooPalette.of(context).accent)),
          LavkooNameText(answer.message!.trim()),
        ],
      ),
    );
  }
}
