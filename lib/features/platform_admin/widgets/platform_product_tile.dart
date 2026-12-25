import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_row_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_product_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// One live product of one market and the state of its shelf, as the platform
/// admin API names it.
///
/// The product's name, how many are on the shelf, the limit that applies to it,
/// and where it would ship from. There is no shop here and no price: who sells it
/// and what it costs are a different question from whether the market has run out
/// of it, and the answer this is made from carries neither.
///
/// The tile does not open: this part of the API lists products and has no answer
/// for one product, so a tile that could be tapped would lead nowhere.
class PlatformProductTile extends StatelessWidget {
  final PlatformProductModel product;

  const PlatformProductTile({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final String? state = PlatformAdminTexts.stockState(context, product);
    final String? source = product.fulfillmentSource;

    return PlatformRowWidget(
      icon: Icons.inventory_2_outlined,
      tone: state == null ? null : _stateColor(context),
      title: product.name,
      tags: [
        // Nothing is said about a shelf that is not short: a tile with no tag is a product with enough of it.
        if (state != null) PlatformAdminTag(label: state, color: _stateColor(context)),
      ],
      facts: [
        // The limit is beside the figure it was read against, so that "low" can be checked by a reader rather than
        // taken on trust.
        [
          '${getTranslated('stock', context)!}: ${product.stock}',
          '${getTranslated('platform_admin_stock_limit', context)!} ${product.stockLimit}',
          if (source != null) PlatformAdminTexts.fulfillmentSource(context, source),
        ].join(' \u00b7 '),
      ],
    );
  }

  /// A shelf that has gone below zero is told from one that is merely short by
  /// its colour, and a product with enough has no tag to colour at all.
  Color _stateColor(BuildContext context) =>
      product.oversold || product.stock == 0
          ? Theme.of(context).colorScheme.error
          : LavkooPalette.of(context).warning;
}
