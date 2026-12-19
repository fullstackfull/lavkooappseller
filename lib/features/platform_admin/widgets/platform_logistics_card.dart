import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_logistics_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_card.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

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
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _Section(child: _Delivery(delivery: logistics.delivery)),
      const SizedBox(height: Dimensions.paddingSizeSmall),
      _Section(child: _Sources(sources: logistics.fulfillmentSources)),
    ]);
  }
}

/// One bordered panel, drawn as the shell's other cards are.
class _Section extends StatelessWidget {
  final Widget child;

  const _Section({required this.child});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          border: Border.all(
              color: Theme.of(context).hintColor.withValues(alpha: .15)),
        ),
        child: child,
      );
}

class _Delivery extends StatelessWidget {
  final PlatformDeliveryState delivery;

  const _Delivery({required this.delivery});

  @override
  Widget build(BuildContext context) {
    final bool? ownMethods = delivery.hasMethodsOfItsOwn;
    final String? reason = delivery.reason;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(
          child: Text(
            getTranslated('platform_admin_can_quote_delivery', context)!,
            style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
          ),
        ),
        PlatformAdminTag(
          label: PlatformAdminTexts.yesOrNo(
              context, delivery.canQuoteADeliveryCharge),
          color: delivery.canQuoteADeliveryCharge
              ? Colors.green.shade700
              : Theme.of(context).colorScheme.error,
        ),
      ]),
      const SizedBox(height: Dimensions.paddingSizeExtraSmall),
      PlatformFigureRow(
        label: getTranslated(
            'platform_admin_delivery_asked_before_selling', context)!,
        value: PlatformAdminTexts.yesOrNo(
            context, delivery.askedBeforeAMarketMaySell),
      ),
      PlatformFigureRow(
        label:
            getTranslated('platform_admin_methods_kept_per_market', context)!,
        value:
            PlatformAdminTexts.yesOrNo(context, delivery.methodsKeptPerMarket),
      ),
      // Asked only once the table can hold an answer. While it carries no
      // market, "no methods of its own" is not false -- it is a question this
      // installation cannot be asked, and a No here would read as a finding.
      if (ownMethods != null)
        PlatformFigureRow(
          label:
              getTranslated('platform_admin_has_methods_of_its_own', context)!,
          value: PlatformAdminTexts.yesOrNo(context, ownMethods),
        ),
      if (reason != null) ...[
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        PlatformFigureNote(
            text: PlatformAdminTexts.deliveryReason(context, reason)),
      ],
    ]);
  }
}

class _Sources extends StatelessWidget {
  final Map<String, int>? sources;

  const _Sources({required this.sources});

  @override
  Widget build(BuildContext context) {
    final Map<String, int>? sources = this.sources;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        getTranslated('platform_admin_where_stock_ships_from', context)!,
        style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
      ),
      const SizedBox(height: Dimensions.paddingSizeExtraSmall),
      // An installation that records no source says so, rather than being drawn
      // as a market that ships everything in house.
      if (sources == null)
        PlatformFigureNote(
            text: getTranslated(
                'platform_admin_no_fulfillment_sources', context)!)
      else if (sources.isEmpty)
        PlatformFigureNote(
            text: getTranslated('platform_admin_no_products', context)!)
      else
        // In the order the server gave them: the platform's own first, then the
        // busiest carrier. Sorting again here would lose that.
        for (final MapEntry<String, int> source in sources.entries)
          PlatformFigureRow(
            label: PlatformAdminTexts.fulfillmentSource(context, source.key),
            value: '${source.value}',
          ),
    ]);
  }
}
