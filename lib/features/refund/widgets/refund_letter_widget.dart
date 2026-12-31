import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_stack_widget.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_facts.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What a customer wrote with a request, as a letter: who, when, and their own words, with a corner of the
/// photographs they sent.
class RefundLetterWidget extends StatelessWidget {
  const RefundLetterWidget({super.key, required this.refund});

  final RefundModel refund;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet = LavkooType.small
        .copyWith(fontWeight: FontWeight.w500, color: palette.mutedText);
    final String name = refund.customerName ??
        getTranslated(
            refund.isOfAGuest ? 'guest_customer' : 'customer_not_available',
            context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(children: <Widget>[
          LavkooFaceWidget(
              name: name,
              address: refund.customer?.imageFullUrl?.path,
              size: 42),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: LavkooType.label
                        .copyWith(fontSize: 15.5, color: palette.text)),
                Text('${getTranslated('order', context)} ${refund.orderId}',
                    style: quiet),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(DayNames.ago(context, refund.createdAt), style: quiet),
        ]),
        if (refund.reasonGiven.isNotEmpty || refund.photos.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 9),
            child: _Words(refund: refund),
          ),
      ],
    );
  }
}

class _Words extends StatelessWidget {
  const _Words({required this.refund});

  final RefundModel refund;

  static const Radius _round = Radius.circular(18);

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      label: getTranslated('reason', context),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.fill,
          borderRadius: const BorderRadiusDirectional.only(
              topStart: Radius.circular(5),
              topEnd: _round,
              bottomStart: _round,
              bottomEnd: _round),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 11),
          child: Row(children: <Widget>[
            Expanded(
              child: LavkooNameText(refund.reasonGiven,
                  maxLines: 3,
                  style: LavkooType.words(15, FontWeight.w500, palette.text)
                      .copyWith(height: 1.5)),
            ),
            if (refund.photos.isNotEmpty) ...<Widget>[
              const SizedBox(width: 12),
              LavkooPhotoStackWidget(urls: refund.photos, size: 40),
            ],
          ]),
        ),
      ),
    );
  }
}
