import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_seller_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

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

    return LavkooStageWidget(
      margin: EdgeInsets.zero,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(getTranslated('platform_admin_who_may_work_here', context)!,
                style: LavkooType.words(
                    17, FontWeight.w800, LavkooPalette.dark.text)),
            const SizedBox(height: 14),
            // A scope that is not recorded shows no figure at all: a nought in its place would read as "nobody holds this
            // market", which is not what an installation with no such table has said.
            if (employees.recorded)
              _Pair(
                  icon: Icons.badge_outlined,
                  first: (
                    employees.scopedToThisMarket ?? 0,
                    getTranslated('platform_admin_staff_hold_this_market', context)!
                  ),
                  second: (
                    employees.withoutAScope ?? 0,
                    getTranslated('platform_admin_staff_reach_every_market', context)!
                  )),
            if (shopPrincipals.recorded)
              _Pair(
                  icon: Icons.storefront_outlined,
                  first: (
                    shopPrincipals.shopsGrantedThisMarket ?? 0,
                    getTranslated('platform_admin_shops_granted_this_market', context)!
                  ),
                  second: (
                    shopPrincipals.staffGrantedThisMarket ?? 0,
                    getTranslated('platform_admin_shop_staff_granted_this_market', context)!
                  )),
            // Said once where both halves say the same thing.
            for (final String reason in <String>{
              if (employeeReason != null) employeeReason,
              if (shopReason != null) shopReason,
            })
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(reason,
                    style: LavkooType.note.copyWith(
                        height: 1.5, color: LavkooPalette.dark.secondText)),
              ),
            const SizedBox(height: 4),
            const LavkooDottedLineWidget(),
            const SizedBox(height: 12),
            LavkooFairLineWidget(
              words: Text(
                  getTranslated('platform_admin_in_house_products', context)!,
                  style: LavkooType.words(
                      14, FontWeight.w600, LavkooPalette.dark.secondText)),
              figure: Text('$inHouseProducts',
                  textAlign: TextAlign.end,
                  style: LavkooType.figure(22,
                      weight: 400, color: LavkooPalette.dark.text)),
            ),
          ]),
    );
  }
}

/// Two counts of people of one kind, side by side under the sign of whom they work for.
class _Pair extends StatelessWidget {
  const _Pair({required this.icon, required this.first, required this.second});

  final IconData icon;
  final (int, String) first;
  final (int, String) second;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Icon(icon, size: 20, color: LavkooPalette.dark.accent),
              ),
              const SizedBox(width: 12),
              for (final (int count, String name) in <(int, String)>[
                first,
                second
              ])
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('$count',
                            style: LavkooType.figure(28,
                                weight: 300, color: LavkooPalette.dark.text)),
                        Text(name,
                            style: LavkooType.note.copyWith(
                                height: 1.4,
                                color: LavkooPalette.dark.secondText)),
                      ]),
                ),
            ]),
      );
}
