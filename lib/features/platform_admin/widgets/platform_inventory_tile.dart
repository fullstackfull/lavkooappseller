import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_inventory_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// One product whose stock is promised to an order or divided between channels,
/// as the platform admin API names it.
///
/// The product is named by its id alone, because this answer names it by its id
/// alone: it is about the counts and not about the catalogue, and the name is on
/// the stock list, which is the list made from the catalogue.
///
/// Each half of the question gets its own line, and a half this installation
/// does not keep gets NO line at all. Nothing here stands in for an absent half:
/// a zero means a count that was made and came to nothing, which is a different
/// answer from a count nobody keeps. Why a line is missing is said once above the
/// list, not once a row.
///
/// The tile does not open: this part of the API lists the counts and has no
/// answer for one product, so a tile that could be tapped would lead nowhere.
class PlatformInventoryTile extends StatelessWidget {
  final PlatformInventoryRow row;

  const PlatformInventoryTile({super.key, required this.row});

  @override
  Widget build(BuildContext context) {
    final String? source = row.fulfillmentSource;
    final int? holds = row.holds;
    final int? pools = row.pools;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(
            color: Theme.of(context).hintColor.withValues(alpha: .15)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(
          spacing: Dimensions.paddingSizeExtraSmall,
          runSpacing: Dimensions.paddingSizeExtraSmall,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '${PlatformAdminTexts.product(context)} #${row.productId}',
              style:
                  robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
            ),
            // Only a pool that could not give every channel its share is marked.
            // A market whose pools all gave their shares is the absence of a
            // problem, and an installation that keeps no pools is not a market
            // whose pools are fine.
            if (row.isShort)
              PlatformAdminTag(
                label: getTranslated('platform_admin_short_units', context)!,
                color: Theme.of(context).colorScheme.error,
              ),
          ],
        ),
        const SizedBox(height: 2),
        _Figures(text: _shelf(context, source)),
        if (holds != null) _Figures(text: _held(context, holds)),
        if (pools != null) _Figures(text: _divided(context, pools)),
      ]),
    );
  }

  /// What is on the shelf before anything is promised out of it, and where it
  /// would ship from.
  String _shelf(BuildContext context, String? source) => <String>[
        '${getTranslated('stock', context)!}: ${row.stock}',
        if (source != null)
          PlatformAdminTexts.fulfillmentSource(context, source),
      ].join(' \u00b7 ');

  /// How much of the shelf is promised to orders: the holds, and the units they
  /// promise between them.
  String _held(BuildContext context, int holds) => <String>[
        '${getTranslated('platform_admin_holds', context)!}: $holds',
        '${getTranslated('reserved', context)!}: ${row.reservedUnits ?? 0}',
      ].join(' \u00b7 ');

  /// How the shelf is divided between channels, and how many units the pools
  /// could not give. The shortfall is shown even at nought, because pools that
  /// are kept and gave every share IS the answer, and leaving it out would read
  /// as a question nobody asked.
  String _divided(BuildContext context, int pools) => <String>[
        '${getTranslated('platform_admin_pools', context)!}: $pools',
        '${getTranslated('platform_admin_short_units', context)!}: ${row.shortUnits ?? 0}',
      ].join(' \u00b7 ');
}

/// One line of a row's figures, in the small print every drill-down row uses.
class _Figures extends StatelessWidget {
  final String text;

  const _Figures({required this.text});

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: robotoRegular.copyWith(
            fontSize: Dimensions.fontSizeSmall,
            color: Theme.of(context).hintColor),
      );
}
