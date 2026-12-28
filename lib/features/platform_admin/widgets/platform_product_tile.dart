import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottle_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_levels_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_product_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One live product of one market on its shelf: a bottle filled as far as the shelf is, with the limit it is read
/// against, so that "low" can be checked rather than taken on trust, and where it would ship from.
///
/// There is no shop here and no price: the answer this is made from carries neither. The tile does not open, because the
/// server has no answer for one product here.
class PlatformProductTile extends StatelessWidget {
  final PlatformProductModel product;

  const PlatformProductTile({super.key, required this.product});

  /// A shelf with this many times its limit is drawn full.
  static const int _full = 4;

  LavkooLevel get _level => product.stock <= 0
      ? LavkooLevel.gone
      : product.low
          ? LavkooLevel.low
          : LavkooLevel.plenty;

  double get _filled => product.stock <= 0
      ? 0
      : product.stockLimit <= 0
          ? 1
          : (product.stock / (product.stockLimit * _full)).clamp(.06, 1);

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? state = PlatformAdminTexts.stockState(context, product);
    final String? source = product.fulfillmentSource;

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LavkooNicheWidget(
            height: 128,
            child: LavkooBottleWidget(
                bottle: LavkooBottle
                    .values[product.id.abs() % LavkooBottle.values.length],
                level: _filled,
                state: _level),
          ),
          const SizedBox(height: 10),
          Text(product.name,
              style: LavkooType.words(14, FontWeight.w700, palette.text)
                  .copyWith(height: 1.35)),
          const SizedBox(height: 4),
          Text('${getTranslated('stock', context)!}: ${product.stock}',
              style: LavkooType.words(
                  17,
                  FontWeight.w800,
                  product.oversold
                      ? palette.error
                      : state == null
                          ? palette.text
                          : palette.warning)),
          // Nothing is said about a shelf that is not short.
          if (state != null)
            Text(state,
                style: LavkooType.words(13, FontWeight.w700,
                    product.oversold ? palette.error : palette.warning)),
          Text(
              listed(context, <String?>[
                '${getTranslated('platform_admin_stock_limit', context)!} ${product.stockLimit}',
                if (source != null)
                  PlatformAdminTexts.fulfillmentSource(context, source),
              ]),
              style: LavkooType.note
                  .copyWith(height: 1.5, color: palette.secondText)),
        ]);
  }
}

/// Two products to a shelf, or one where the letters are large.
List<Widget> platformShelvesOf(
    BuildContext context, List<PlatformProductModel> products) {
  final int inARow =
      MediaQuery.textScalerOf(context).scale(1) > 1.4 ? 1 : 2;

  return <Widget>[
    for (int at = 0; at < products.length; at += inARow)
      Padding(
        padding: const EdgeInsets.only(bottom: 22),
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: <Widget>[
              for (int next = at; next < at + inARow; next++)
                Expanded(
                    child: next < products.length
                        ? PlatformProductTile(product: products[next])
                        : const SizedBox()),
            ]),
      ),
  ];
}
