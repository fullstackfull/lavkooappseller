import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:syriacosmeticsmanger/features/storefront/controllers/seller_market_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_name_widget.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_names.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

/// The market the seller works in, by its flag and its everyday name, for the title area of the screens that show money. Its text
/// grows with the text size of the phone only up to one and three tenths, as the title of an app bar does, so that on a narrow phone
/// it never takes the room of the title.
class MarketLabel extends StatelessWidget {
  static const double _maxTextScaleFactor = 1.3;

  /// The most of the width of the phone it takes.
  static const double _part = .36;

  const MarketLabel({super.key, this.marketController});

  /// The market controller to follow; the one of the app when none is given.
  final SellerMarketController? marketController;

  @override
  Widget build(BuildContext context) {
    final SellerMarketController controller =
        marketController ?? GetIt.instance<SellerMarketController>();

    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? child) {
        final String? name = MarketNames.shortOf(controller.market, context);
        if (name == null) return const SizedBox.shrink();
        final LavkooPalette palette = LavkooPalette.of(context);

        return Container(
          margin: const EdgeInsetsDirectional.only(
              end: Dimensions.paddingSizeSmall),
          constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * _part),
          padding: const EdgeInsetsDirectional.fromSTEB(8, 6, 11, 6),
          decoration: BoxDecoration(
            color: palette.fill,
            borderRadius: BorderRadius.circular(Dimensions.radiusPill),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [
            MarketFlagWidget(
                code: controller.market.countryCode!, width: 19),
            Flexible(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: _maxTextScaleFactor),
                style: LavkooType.words(13, FontWeight.w700, palette.text),
              ),
            ),
          ]),
        );
      },
    );
  }
}
