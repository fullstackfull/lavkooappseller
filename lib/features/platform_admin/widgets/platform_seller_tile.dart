import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/awning_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_seller_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One shop that sells in one market, as its front on the street: the awning is out once the shop is approved, and what
/// it holds of this market stands beside its name.
///
/// The trading name and nothing of the person behind it. The number of the seller is here because that is what an operator
/// follows into the panel for the rest; the tile does not open, because the server has no answer for one shop.
class PlatformSellerTile extends StatelessWidget {
  final PlatformSellerModel seller;

  const PlatformSellerTile({super.key, required this.seller});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? shopName = seller.shopName;
    final String? status = seller.status;
    final int? shopId = seller.shopId;

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      _Front(name: shopName, isOpen: status == 'approved'),
      const SizedBox(width: 16),
      Expanded(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // A shop with no trading name says that, rather than being named after its account.
              LavkooNameText(
                  shopName ??
                      getTranslated('platform_admin_shop_not_named', context)!,
                  style: LavkooType.words(16, FontWeight.w800,
                          shopName == null ? palette.mutedText : palette.text)
                      .copyWith(height: 1.35)),
              Text('${getTranslated('products', context)!}: ${seller.liveProducts}',
                  style: LavkooType.words(14, FontWeight.w700, palette.accent)
                      .copyWith(height: 1.6)),
              Text(
                  listed(context, <String?>[
                    '${getTranslated('seller', context)!} #${seller.sellerId}',
                    if (shopId != null)
                      '${getTranslated('platform_admin_seller_task_shop', context)!}: $shopId',
                  ]),
                  style: LavkooType.note.copyWith(color: palette.secondText)),
              if (status != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: PlatformAdminTag(
                      label: PlatformAdminTexts.shopStatus(context, status),
                      color: _statusColour(palette, status)),
                ),
            ]),
      ),
    ]);
  }

  /// The colour never says more than the word: a status this version of the app has not heard of is shown without a claim.
  static Color _statusColour(LavkooPalette palette, String status) =>
      switch (status) {
        'approved' => palette.success,
        'rejected' => palette.error,
        'pending' => palette.warning,
        _ => palette.mutedText,
      };
}

/// The window of a shop with the first letter of its name, under its awning.
class _Front extends StatelessWidget {
  const _Front({required this.name, required this.isOpen});

  final String? name;
  final bool isOpen;

  static const double _width = 74;
  static const double _drawnWide = 150;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String letter = (name?.trim().characters.firstOrNull ?? '').toUpperCase();

    return ExcludeSemantics(
      child: SizedBox(
        width: _width,
        height: 84,
        child: Stack(children: <Widget>[
          PositionedDirectional(
            start: 4,
            end: 4,
            top: 6,
            bottom: 0,
            child: Container(
              alignment: const Alignment(0, .55),
              decoration: BoxDecoration(
                color: palette.surfaceAlt,
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(10)),
                border: Border.all(color: palette.strongBorder),
              ),
              child: Text(letter,
                  textScaler: TextScaler.noScaling,
                  style: LavkooType.words(24, FontWeight.w300, palette.text)),
            ),
          ),
          PositionedDirectional(
            start: 0,
            end: 0,
            top: 0,
            child: FittedBox(
              child: SizedBox(
                  width: _drawnWide, child: AwningWidget(isOut: isOpen)),
            ),
          ),
        ]),
      ),
    );
  }
}
