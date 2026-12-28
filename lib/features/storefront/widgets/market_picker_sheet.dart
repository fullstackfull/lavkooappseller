import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/storefront/controllers/seller_market_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_name_widget.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The markets a seller can work in, each in the arch of its own door, the one worked in now with the light on. Choosing one closes the
/// sheet and saves the choice, and says so when the choice could not be saved.
class MarketPickerSheet extends StatelessWidget {
  const MarketPickerSheet({super.key, required this.marketController});

  final SellerMarketController marketController;

  static const double _gap = 12;

  /// The least room a door needs for its name.
  static const double _leastWidth = 96;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooSheetWidget(
      title: getTranslated('select_market', context)!,
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(getTranslated('what_a_market_changes', context)!,
                style: LavkooType.note
                    .copyWith(height: 1.6, color: palette.secondText)),
            const SizedBox(height: 20),
            LayoutBuilder(builder: (BuildContext context, BoxConstraints room) {
              final int inARow = ((room.maxWidth + _gap) / (_leastWidth + _gap))
                  .floor()
                  .clamp(2, 4);
              final double width =
                  (room.maxWidth - _gap * (inARow - 1)) / inARow;

              return Wrap(spacing: _gap, runSpacing: 20, children: <Widget>[
                for (final MarketScope scope in marketController.markets)
                  SizedBox(
                    width: width,
                    child: _DoorOfAMarket(
                      width: width,
                      scope: scope,
                      isWorkedIn: scope == marketController.market,
                      onTap: () => _choose(context, scope),
                    ),
                  ),
              ]);
            }),
          ]),
    );
  }

  Future<void> _choose(BuildContext context, MarketScope scope) async {
    Navigator.of(context).pop();
    final bool saved = await marketController.choose(scope);
    if (!saved && Get.context != null) {
      showCustomSnackBarWidget(
          getTranslated('market_not_changed', Get.context!), Get.context,
          sanckBarType: SnackBarType.error);
    }
  }
}

/// One market: its flag in the arch, its name and its money under it.
class _DoorOfAMarket extends StatelessWidget {
  const _DoorOfAMarket(
      {required this.width,
      required this.scope,
      required this.isWorkedIn,
      required this.onTap});

  final double width;
  final MarketScope scope;
  final bool isWorkedIn;
  final VoidCallback onTap;

  static const double _height = 104;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      button: true,
      selected: isWorkedIn,
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.vertical(
            top: Radius.circular(60), bottom: Radius.circular(16)),
        child: Column(children: <Widget>[
          Stack(children: <Widget>[
            LavkooNicheWidget(
              width: width,
              height: _height,
              glow: isWorkedIn ? LavkooLight.sandLamp[1] : null,
              isChosen: isWorkedIn,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 26),
                child: MarketFlagWidget(code: scope.countryCode!, width: 52),
              ),
            ),
            if (isWorkedIn)
              PositionedDirectional(
                top: 0,
                end: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                      color: palette.background, shape: BoxShape.circle),
                  child:
                      Icon(Icons.check_circle, color: palette.accent, size: 26),
                ),
              ),
          ]),
          const SizedBox(height: 8),
          Text(MarketNames.of(scope, context)!,
              textAlign: TextAlign.center,
              style: LavkooType.words(
                      14,
                      isWorkedIn ? FontWeight.w800 : FontWeight.w500,
                      palette.text)
                  .copyWith(height: 1.35)),
          Text(scope.currencyCode ?? '',
              style: LavkooType.note
                  .copyWith(fontSize: 13, color: palette.mutedText)),
          const SizedBox(height: 4),
        ]),
      ),
    );
  }
}
