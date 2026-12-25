import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/storefront/controllers/seller_market_controller.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The markets a seller can work in, the one worked in now marked. Choosing one closes the sheet and saves the choice, and says so when
/// the choice could not be saved.
class MarketPickerSheet extends StatelessWidget {
  const MarketPickerSheet({super.key, required this.marketController});

  final SellerMarketController marketController;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: LavkooPalette.of(context).background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(LavkooShape.card)),
      ),
      child: SafeArea(
        top: false,
        child: LavkooSheetWidget(
          title: getTranslated('select_market', context)!,
          child: LavkooRowsWidget(margin: EdgeInsets.zero, children: [
            for (final MarketScope scope in marketController.markets)
              _MarketOption(
                scope: scope,
                selected: scope == marketController.market,
                onTap: () => _choose(context, scope),
              ),
          ]),
        ),
      ),
    );
  }

  Future<void> _choose(BuildContext context, MarketScope scope) async {
    Navigator.of(context).pop();
    final bool saved = await marketController.choose(scope);
    if (!saved && Get.context != null) {
      showCustomSnackBarWidget(getTranslated('market_not_changed', Get.context!), Get.context, sanckBarType: SnackBarType.error);
    }
  }
}

class _MarketOption extends StatelessWidget {
  const _MarketOption({required this.scope, required this.selected, required this.onTap});

  final MarketScope scope;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(MarketNames.of(scope, context)!,
                    style: (selected ? robotoBold : robotoMedium).copyWith(fontSize: 15.5, color: palette.text)),
                Text('${scope.countryCode} · ${scope.currencyCode}',
                    style: robotoRegular.copyWith(fontSize: 13, height: 1.6, color: palette.mutedText)),
              ]),
            ),
            if (selected) Icon(Icons.check_circle, color: palette.primary, size: 22),
          ]),
        ),
      ),
    );
  }
}
