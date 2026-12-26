import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/features/storefront/controllers/seller_market_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_names.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_picker_sheet.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The entry of the "more" screen that shows the market the seller works in and opens the list of markets to change it.
class MarketSelectorTile extends StatelessWidget {
  const MarketSelectorTile({super.key, this.marketController});

  /// The market controller to follow and change; the one of the app when none is given.
  final SellerMarketController? marketController;

  @override
  Widget build(BuildContext context) {
    final SellerMarketController controller = marketController ?? GetIt.instance<SellerMarketController>();

    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? child) {
        final LavkooPalette palette = LavkooPalette.of(context);

        return LavkooCardWidget(
          margin: const EdgeInsets.only(bottom: 24),
          corner: LavkooShape.inner,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          onTap: () => _openMarkets(context, controller),
          child: Row(children: [
            Icon(Icons.public_rounded, size: 22, color: palette.primary),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(getTranslated('market', context)!,
                style: robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText),
              ),
              Text(MarketNames.of(controller.market, context) ?? '',
                style: robotoBold.copyWith(fontSize: 15, color: palette.text),
              ),
            ])),
            Icon(Icons.unfold_more_rounded, color: palette.primary, size: 22),
          ]),
        );
      },
    );
  }

  void _openMarkets(BuildContext context, SellerMarketController controller) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) => MarketPickerSheet(marketController: controller),
    );
  }
}
