import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_seller_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// One shop that sells in one market, as the platform admin API names it.
///
/// The TRADING NAME and nothing of the person behind it. That name is what the
/// storefront publishes to every shopper, as a product's name is; the account
/// holder's own name, e-mail and telephone number are not in the answer this is
/// made from and are not shown here. The seller id is, because that is what an
/// operator follows into the desktop panel for the rest.
///
/// The tile does not open: this part of the API lists shops and has no answer for
/// one shop, so a tile that could be tapped would lead nowhere.
class PlatformSellerTile extends StatelessWidget {
  final PlatformSellerModel seller;

  const PlatformSellerTile({super.key, required this.seller});

  @override
  Widget build(BuildContext context) {
    final String? shopName = seller.shopName;
    final String? status = seller.status;
    final int? shopId = seller.shopId;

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
            // A shop with no trading name says that, rather than being named
            // after its account: an id is not a name a shopper would know.
            Text(
              shopName ??
                  getTranslated('platform_admin_shop_not_named', context)!,
              style:
                  robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
            ),
            if (status != null)
              PlatformAdminTag(
                label: PlatformAdminTexts.shopStatus(context, status),
                color: _statusColour(context, status),
              ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          <String>[
            '${getTranslated('seller', context)!} #${seller.sellerId}',
            if (shopId != null)
              '${getTranslated('shop_name', context)!} #$shopId',
            '${getTranslated('products', context)!}: ${seller.liveProducts}',
          ].join(' \u00b7 '),
          style: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: Theme.of(context).hintColor),
        ),
      ]),
    );
  }

  /// A shop still waiting or turned down is told from an approved one by its
  /// colour, and the colour never says more than the word beside it, so a status
  /// this version of the app has not heard of is shown without a claim about it.
  Color _statusColour(BuildContext context, String status) => switch (status) {
        'approved' => Colors.green.shade700,
        'rejected' => Theme.of(context).colorScheme.error,
        _ => Theme.of(context).hintColor,
      };
}
