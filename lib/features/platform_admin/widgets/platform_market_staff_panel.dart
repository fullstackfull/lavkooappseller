import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_seller_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_market_card.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// What the shops list says about the market as a whole: the platform's own
/// catalogue, and who may work here.
///
/// It sits above the rows because none of it is a row. The platform's own
/// products are not a seventh shop, and the staff figures are about people and
/// not about shops at all.
///
/// Each half of the staff question says whether it is kept and enforced before
/// it shows a figure, and shows NO figure when it is not kept. A market with
/// nobody scoped to it and a market where scopes are switched off look identical
/// in a number and are opposite in meaning, so the one that applies is written
/// out under the figures rather than left to a reader to assume.
class PlatformMarketStaffPanel extends StatelessWidget {
  /// How many of this market's live products the platform sells itself.
  final int inHouseProducts;

  final PlatformEmployeeScope employees;
  final PlatformShopPrincipalScope shopPrincipals;

  const PlatformMarketStaffPanel({
    super.key,
    required this.inHouseProducts,
    required this.employees,
    required this.shopPrincipals,
  });

  @override
  Widget build(BuildContext context) {
    final String? employeeReason =
        PlatformAdminTexts.marketScopeReason(context, employees.reason);
    final String? shopReason =
        PlatformAdminTexts.marketScopeReason(context, shopPrincipals.reason);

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
        PlatformFigureRow(
          label: getTranslated('platform_admin_in_house_products', context)!,
          value: '$inHouseProducts',
        ),
        const SizedBox(height: Dimensions.paddingSizeSmall),
        Text(
          getTranslated('platform_admin_who_may_work_here', context)!,
          style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall),
        ),
        const SizedBox(height: 2),
        // A scope that is not recorded shows no figure at all: a nought in its
        // place would read as "nobody holds this market", which is not what an
        // installation with no such table has said.
        if (employees.recorded) ...[
          PlatformFigureRow(
            label: getTranslated(
                'platform_admin_staff_hold_this_market', context)!,
            value: '${employees.scopedToThisMarket ?? 0}',
          ),
          PlatformFigureRow(
            label: getTranslated(
                'platform_admin_staff_reach_every_market', context)!,
            value: '${employees.withoutAScope ?? 0}',
          ),
        ],
        if (shopPrincipals.recorded) ...[
          PlatformFigureRow(
            label: getTranslated(
                'platform_admin_shops_granted_this_market', context)!,
            value: '${shopPrincipals.shopsGrantedThisMarket ?? 0}',
          ),
          PlatformFigureRow(
            label: getTranslated(
                'platform_admin_shop_staff_granted_this_market', context)!,
            value: '${shopPrincipals.staffGrantedThisMarket ?? 0}',
          ),
        ],
        // Said once where both halves say the same thing, because two copies of
        // one sentence read as two separate findings.
        for (final String reason in <String>{
          if (employeeReason != null) employeeReason,
          if (shopReason != null) shopReason,
        }) ...[
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          PlatformFigureNote(text: reason),
        ],
      ]),
    );
  }
}
