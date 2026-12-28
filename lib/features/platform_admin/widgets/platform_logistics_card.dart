import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_logistics_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_barrier.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_card.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Whether ONE market can get a parcel to a customer, and what it would ship
/// with.
///
/// Two sections because the answer has two, and they are different kinds of
/// fact: whether a delivery charge can be quoted at all is the selling gate's
/// verdict, and where the stock would ship from is the products' own answer.
///
/// The verdict carries the gate's REASON under it, always, because yes and no
/// each have more than one cause and an operator acts on the cause. A market
/// that can quote because a method of its own is offered and one that can quote
/// because nobody is asking yet read identically in the verdict alone.
class PlatformLogisticsCard extends StatelessWidget {
  final PlatformLogisticsState logistics;

  const PlatformLogisticsCard({super.key, required this.logistics});

  @override
  Widget build(BuildContext context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _Delivery(delivery: logistics.delivery),
            const SizedBox(height: 28),
            _Sources(sources: logistics.fulfillmentSources),
          ]);
}

/// The van at the bar: it is up where a delivery can be quoted, and the reason stands under the answer.
class _Delivery extends StatelessWidget {
  final PlatformDeliveryState delivery;

  const _Delivery({required this.delivery});

  @override
  Widget build(BuildContext context) {
    final bool? ownMethods = delivery.hasMethodsOfItsOwn;
    final String? reason = delivery.reason;
    final bool may = delivery.canQuoteADeliveryCharge;

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LavkooStageWidget(
            margin: EdgeInsets.zero,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  PlatformBarrier(isUp: may),
                  const SizedBox(height: 14),
                  Text(
                      getTranslated(
                          'platform_admin_can_quote_delivery', context)!,
                      style: LavkooType.words(
                          14, FontWeight.w600, LavkooPalette.dark.secondText)),
                  Text(PlatformAdminTexts.yesOrNo(context, may),
                      style: LavkooType.words(
                              32,
                              FontWeight.w300,
                              may
                                  ? LavkooPalette.dark.text
                                  : LavkooPalette.dark.warning)
                          .copyWith(height: 1.3)),
                  if (reason != null)
                    Text(PlatformAdminTexts.deliveryReason(context, reason),
                        style: LavkooType.note.copyWith(
                            height: 1.5,
                            color: LavkooPalette.dark.secondText)),
                ]),
          ),
          const SizedBox(height: 14),
          PlatformFigureRow(
            label: getTranslated(
                'platform_admin_delivery_asked_before_selling', context)!,
            value: PlatformAdminTexts.yesOrNo(
                context, delivery.askedBeforeAMarketMaySell),
          ),
          PlatformFigureRow(
            label: getTranslated(
                'platform_admin_methods_kept_per_market', context)!,
            value: PlatformAdminTexts.yesOrNo(
                context, delivery.methodsKeptPerMarket),
          ),
          // Asked only once the table can hold an answer: a No here would otherwise read as a finding.
          if (ownMethods != null)
            PlatformFigureRow(
              label: getTranslated(
                  'platform_admin_has_methods_of_its_own', context)!,
              value: PlatformAdminTexts.yesOrNo(context, ownMethods),
            ),
        ]);
  }
}

/// Every source as the pile of parcels it would send, in the order the server gave them: the platform's own first, then
/// the busiest carrier.
class _Sources extends StatelessWidget {
  final Map<String, int>? sources;

  const _Sources({required this.sources});

  @override
  Widget build(BuildContext context) {
    final Map<String, int>? sources = this.sources;
    final int most = sources == null || sources.isEmpty
        ? 0
        : sources.values.reduce(math.max);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(getTranslated('platform_admin_where_stock_ships_from', context)!,
              style: LavkooType.words(
                  17, FontWeight.w800, LavkooPalette.of(context).text)),
          const SizedBox(height: 12),
          // An installation that records no source says so, rather than being drawn as a market that ships everything in
          // house.
          if (sources == null)
            PlatformFigureNote(
                text: getTranslated(
                    'platform_admin_no_fulfillment_sources', context)!)
          else if (sources.isEmpty)
            PlatformFigureNote(
                text: getTranslated('platform_admin_no_products', context)!)
          else
            for (final MapEntry<String, int> source in sources.entries)
              _Pile(
                name:
                    PlatformAdminTexts.fulfillmentSource(context, source.key),
                count: source.value,
                share: most == 0 ? 0 : source.value / most,
                isOwn: source.key == 'in_house',
              ),
        ]);
  }
}

class _Pile extends StatelessWidget {
  const _Pile(
      {required this.name,
      required this.count,
      required this.share,
      required this.isOwn});

  final String name;
  final int count;
  final double share;
  final bool isOwn;

  static const int _parcels = 10;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final int full =
        count == 0 ? 0 : (share * _parcels).round().clamp(1, _parcels);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(children: <Widget>[
        Icon(isOwn ? Icons.storefront_outlined : Icons.local_shipping_outlined,
            size: 24, color: palette.accent),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                LavkooNameText(name,
                    style: LavkooType.words(14, FontWeight.w700, palette.text)),
                const SizedBox(height: 6),
                ExcludeSemantics(
                  child: Row(children: <Widget>[
                    for (int at = 0; at < _parcels; at++)
                      Expanded(
                        child: Container(
                          height: 13,
                          margin: const EdgeInsetsDirectional.only(end: 3),
                          decoration: BoxDecoration(
                            color: at < full
                                ? isOwn
                                    ? palette.success
                                    : palette.badge
                                : palette.fill,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                  ]),
                ),
              ]),
        ),
        const SizedBox(width: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 112),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('$count',
                style:
                    LavkooType.figure(24, weight: 300, color: palette.text)),
          ),
        ),
      ]),
    );
  }
}
