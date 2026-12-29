import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/brand_claims/controllers/brand_claim_controller.dart';
import 'package:syriacosmeticsmanger/features/brand_claims/domain/models/brand_claim_models.dart';
import 'package:syriacosmeticsmanger/features/brand_claims/widgets/claim_sheet_widget.dart';
import 'package:syriacosmeticsmanger/features/brand_claims/widgets/letter_of_a_claim_widget.dart';
import 'package:syriacosmeticsmanger/features/brand_claims/widgets/plate_of_a_brand_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Which brands this shop sells under, and what has been done about each.
///
/// Built around the question a seller has — which of my brands is going to be a
/// problem — rather than around the claims table. Brands that wait for a proof
/// come first as letters, then the letters that are on their way, and the
/// brands nobody asks anything about hang as small plates on the wall.
class BrandClaimsScreen extends StatefulWidget {
  const BrandClaimsScreen({super.key});

  @override
  State<BrandClaimsScreen> createState() => _BrandClaimsScreenState();
}

class _BrandClaimsScreenState extends State<BrandClaimsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Provider.of<BrandClaimController>(context, listen: false).load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('brands', context)),
      body: Consumer<BrandClaimController>(builder: (_, BrandClaimController brands, __) => _page(brands)),
    );
  }

  Widget _page(BrandClaimController brands) {
    if (brands.isLoading && brands.exposure.isEmpty && brands.claims.isEmpty) {
      return const LavkooBonesWidget(height: 150, count: 4, padding: EdgeInsets.fromLTRB(16, 8, 16, 0));
    }
    if (brands.exposure.isEmpty && brands.whyNotRead() != null) {
      return LavkooUnreadWidget(why: brands.whyNotRead(), again: brands.load);
    }
    if (brands.exposure.isEmpty) {
      return LavkooEmptyWidget(
        scene: LavkooScene.shelf,
        title: getTranslated('you_do_not_sell_under_any_brand', context) ?? '',
        note: getTranslated('brand_give_a_product_its_brand', context),
      );
    }

    return RefreshIndicator(onRefresh: brands.load, child: _wall(brands));
  }

  Widget _wall(BrandClaimController brands) {
    final List<BrandExposureModel> waiting = brands.brandsNeedingAction;
    final List<BrandExposureModel> open = <BrandExposureModel>[
      ...brands.exposure.where((BrandExposureModel brand) => !brand.needsAction),
    ];
    final List<BrandExposureModel> written = <BrandExposureModel>[
      ...open.where((BrandExposureModel brand) => brands.claimFor(brand.brandId) != null),
    ];
    final List<BrandExposureModel> unasked = <BrandExposureModel>[
      ...open.where((BrandExposureModel brand) => brands.claimFor(brand.brandId) == null),
    ];
    final String? rule = getTranslated(brands.enforcing ? 'brand_enforcement_is_on' : 'brand_enforcement_is_off', context);
    const EdgeInsets title = EdgeInsets.fromLTRB(4, 18, 4, 14);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: <Widget>[
        if (waiting.isNotEmpty)
          LavkooSectionTitleWidget(
              title: getTranslated('brand_waits_for_proof', context) ?? '', note: rule, padding: title),
        for (final BrandExposureModel brand in waiting) _letter(brands, brand),
        if (written.isNotEmpty)
          LavkooSectionTitleWidget(title: getTranslated('brand_your_requests', context) ?? '', padding: title),
        for (final BrandExposureModel brand in written) _letter(brands, brand),
        if (unasked.isNotEmpty) ...<Widget>[
          LavkooSectionTitleWidget(
            title: getTranslated('brand_open_to_you', context) ?? '',
            note: <String?>[if (waiting.isEmpty) rule, getTranslated('brand_touch_to_prove', context)]
                .whereType<String>()
                .join(' '),
            padding: title,
          ),
          _plates(unasked),
        ],
      ],
    );
  }

  Widget _letter(BrandClaimController brands, BrandExposureModel brand) {
    final BrandClaimModel? claim = brands.claimFor(brand.brandId);

    return LetterOfAClaimWidget(
      brand: brand,
      claim: claim,
      isHeldBack: brands.enforcing,
      isBusy: brands.isBusy,
      onWrite: () => _openClaimSheet(brand),
      onSend: () => _send(brands, claim!),
      onTakeBack: () => _askToTakeBack(brands, claim!),
    );
  }

  Widget _plates(List<BrandExposureModel> brands) {
    const double gap = 10;
    final int inARow = MediaQuery.sizeOf(context).width < 340 ? 1 : 2;

    return Column(spacing: gap, children: <Widget>[
      for (int from = 0; from < brands.length; from += inARow)
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: gap, children: <Widget>[
            for (int at = from; at < from + inARow; at++)
              Expanded(
                child: at < brands.length
                    ? PlateOfABrandWidget(brand: brands[at], onTap: () => _openClaimSheet(brands[at]))
                    : const SizedBox.shrink(),
              ),
          ]),
        ),
    ]);
  }

  Future<void> _openClaimSheet(BrandExposureModel brand) =>
      showLavkooSheet<void>(context, (_) => ClaimSheetWidget(brand: brand));

  Future<void> _send(BrandClaimController brands, BrandClaimModel claim) async {
    if (await brands.submit(claim.id)) LavkooHaptics.success();
  }

  Future<void> _askToTakeBack(BrandClaimController brands, BrandClaimModel claim) => LavkooAskWidget.show(
        context,
        title: getTranslated('claim_take_back_ask', context) ?? '',
        note: getTranslated('claim_take_back_note', context) ?? '',
        action: getTranslated('take_it_back', context) ?? '',
        onYes: () => brands.withdraw(claim.id),
      );
}
