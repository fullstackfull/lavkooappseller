import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_inventory_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_promised_shelf.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One product whose stock is promised to an order or divided between channels, as a row of its bottles: the promised
/// ones wear their ribbon, and one that is promised without being there is only an outline.
///
/// The product is named by its number alone, because this answer names it so. A half of the question this installation
/// does not keep gets no line at all: a zero means a count that was made and came to nothing, which is a different answer
/// from a count nobody keeps. Why a line is missing is said once above the list.
class PlatformInventoryTile extends StatelessWidget {
  final PlatformInventoryRow row;

  const PlatformInventoryTile({super.key, required this.row});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? source = row.fulfillmentSource;
    final int? holds = row.holds;
    final int? pools = row.pools;

    return PlatformAdminPanel(
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 4,
                children: <Widget>[
                  Text(
                      '${PlatformAdminTexts.product(context)} #${row.productId}',
                      style:
                          LavkooType.words(16, FontWeight.w800, palette.text)),
                  // Only a pool that could not give every channel its share is marked.
                  if (row.isShort)
                    PlatformAdminTag(
                      label:
                          getTranslated('platform_admin_short_units', context)!,
                      color: palette.warning,
                    ),
                ]),
            const SizedBox(height: 14),
            PlatformPromisedShelf(
                stock: row.stock, promised: row.reservedUnits ?? 0),
            const SizedBox(height: 10),
            _line(
                palette,
                listed(context, <String?>[
                  '${getTranslated('stock', context)!}: ${row.stock}',
                  if (source != null)
                    PlatformAdminTexts.fulfillmentSource(context, source),
                ]),
                isStrong: true),
            if (holds != null)
              _line(
                  palette,
                  listed(context, <String?>[
                    '${getTranslated('platform_admin_holds', context)!}: $holds',
                    '${getTranslated('reserved', context)!}: ${row.reservedUnits ?? 0}',
                  ])),
            // The shortfall is shown even at nought: pools that are kept and gave every share is the answer.
            if (pools != null)
              _line(
                  palette,
                  listed(context, <String?>[
                    '${getTranslated('platform_admin_pools', context)!}: $pools',
                    '${getTranslated('platform_admin_short_units', context)!}: ${row.shortUnits ?? 0}',
                  ])),
          ]),
    );
  }

  static Widget _line(LavkooPalette palette, String words,
          {bool isStrong = false}) =>
      Text(words,
          style: LavkooType.words(
                  14,
                  isStrong ? FontWeight.w700 : FontWeight.w500,
                  isStrong ? palette.text : palette.secondText)
              .copyWith(height: 1.6));
}
