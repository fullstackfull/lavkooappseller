import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/storefront/controllers/seller_market_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_name_widget.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_names.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_picker_sheet.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The market the seller works in, under its flag, and the way to another one. It stands at the foot of what it belongs to.
class MarketSelectorTile extends StatelessWidget {
  const MarketSelectorTile({super.key, this.marketController});

  /// The market controller to follow and change; the one of the app when none is given.
  final SellerMarketController? marketController;

  @override
  Widget build(BuildContext context) {
    final SellerMarketController controller =
        marketController ?? GetIt.instance<SellerMarketController>();

    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? child) {
        final LavkooPalette palette = LavkooPalette.of(context);
        final String? code = controller.market.countryCode;

        return Material(
          color: palette.fill,
          borderRadius: BorderRadius.circular(LavkooShape.inner),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _openMarkets(context, controller),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 60),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                child: Row(spacing: 12, children: <Widget>[
                  if (code == null)
                    Icon(Icons.public_rounded, color: palette.text)
                  else
                    MarketFlagWidget(code: code, width: 34),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(getTranslated('market', context)!,
                              style: LavkooType.note.copyWith(
                                  fontSize: 13, color: palette.mutedText)),
                          Text(MarketNames.of(controller.market, context) ?? '',
                              style: LavkooType.words(
                                  15, FontWeight.w700, palette.text)),
                        ]),
                  ),
                  Icon(Icons.unfold_more_rounded, color: palette.text),
                ]),
              ),
            ),
          ),
        );
      },
    );
  }

  void _openMarkets(BuildContext context, SellerMarketController controller) {
    showLavkooSheet<void>(
        context,
        (BuildContext sheetContext) =>
            MarketPickerSheet(marketController: controller));
  }
}
