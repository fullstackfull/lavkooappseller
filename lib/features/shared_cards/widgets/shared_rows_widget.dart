import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/features/shared_cards/domain/models/shared_offer.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Where one product of the shop stands beside those of other sellers, and the one reason for it.
class SharedOfferWidget extends StatelessWidget {
  const SharedOfferWidget(
      {super.key, required this.offer, required this.onLeave});

  final SharedOffer offer;
  final VoidCallback? onLeave;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int? place = offer.place;

    return _Row(
      product: offer.product,
      pill: LavkooPillWidget(
        text: place == null
            ? getTranslated('not_shown', context)!
            : getTranslated('place_of_sellers', context)!
                .replaceFirst('{place}', '$place')
                .replaceFirst('{sellers}', '${offer.sellers}'),
        color: place == 1 ? palette.success : palette.mutedText,
      ),
      lines: <String>[
        getTranslated('card_why_${offer.why}', context) ?? '',
        '${getTranslated('price', context)}: ${PriceConverter.convertPrice(context, offer.price)} · ${getTranslated('delivery', context)}: ${PriceConverter.convertPrice(context, offer.delivery)}',
      ],
      action: getTranslated('leave_the_card', context)!,
      onAction: onLeave,
    );
  }
}

/// What the shop asked for, how far it has come, and why it was refused.
class SharedRequestWidget extends StatelessWidget {
  const SharedRequestWidget(
      {super.key, required this.request, required this.onWithdraw});

  final SharedRequest request;
  final VoidCallback? onWithdraw;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return _Row(
      product: request.product,
      pill: LavkooPillWidget(
        text: getTranslated('card_request_${request.status}', context) ?? '',
        color: switch (request.status) {
          'joined' => palette.success,
          'refused' => palette.error,
          'waiting' => palette.warning,
          _ => palette.mutedText,
        },
      ),
      lines: <String>[
        '${getTranslated('the_same_as', context)} ${lavkooApart(request.withProduct?.name ?? getTranslated('product_is_gone', context)!)}',
        if (request.reason.isNotEmpty) lavkooApart(request.reason),
      ],
      action: request.isWaiting ? getTranslated('take_it_back', context) : null,
      onAction: onWithdraw,
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(
      {required this.product,
      required this.pill,
      required this.lines,
      required this.action,
      required this.onAction});

  final SharedProduct? product;
  final Widget pill;
  final List<String> lines;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      LavkooPhotoWidget.arched(url: product?.photo ?? '', size: 56),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
                lavkooApart(product?.name ??
                    getTranslated('product_is_gone', context)!),
                style: LavkooType.label.copyWith(color: palette.text)),
            const SizedBox(height: 6),
            pill,
            for (final String line in lines)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(line,
                    style: LavkooType.note.copyWith(
                        fontSize: 13, height: 1.5, color: palette.secondText)),
              ),
            if (action case final String action)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(onPressed: onAction, child: Text(action)),
              ),
          ],
        ),
      ),
    ]);
  }
}
