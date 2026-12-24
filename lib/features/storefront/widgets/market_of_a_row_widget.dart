import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/markets_on_offer.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// Which market a bank account or a document of the shop is for. It draws nothing where there is nothing to choose.
class MarketOfARowWidget extends StatelessWidget {
  final MarketsOnOffer? offered;
  final String? chosen;
  final ValueChanged<String?> onChanged;

  /// The language key of the line that says what the choice does.
  final String help;

  const MarketOfARowWidget(
      {super.key,
      required this.offered,
      required this.chosen,
      required this.onChanged,
      required this.help});

  /// The name of the market a row is filed under, and that it serves them all when it names none.
  static String nameOf(String? country, BuildContext context) =>
      MarketNames.ofCode(country, context) ??
      getTranslated('every_market', context) ??
      '';

  /// The line a list writes under a row, or null where markets say nothing the reader does not know.
  static String? lineOf(
          {required MarketsOnOffer? offered,
          required String? country,
          required BuildContext context}) =>
      country != null || (offered?.asksForOne ?? false)
          ? '${getTranslated('market', context)}: ${nameOf(country, context)}'
          : null;

  @override
  Widget build(BuildContext context) {
    final MarketsOnOffer? offered = this.offered;
    if (offered == null || !offered.asksForOne) {
      return const SizedBox.shrink();
    }

    final TextStyle style = robotoRegular.copyWith(
        color: Theme.of(context).textTheme.bodyLarge?.color);

    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(getTranslated('market', context) ?? '', style: style),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeSmall),
          decoration: BoxDecoration(
            border: Border.all(
                color: Theme.of(context).hintColor.withValues(alpha: .3)),
            borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
          ),
          child: DropdownButton<String>(
            value: chosen,
            isExpanded: true,
            underline: const SizedBox(),
            hint: Text(getTranslated('choose_the_market', context) ?? '',
                style:
                    robotoRegular.copyWith(color: Theme.of(context).hintColor)),
            items: offered.choices
                .map((String choice) => DropdownMenuItem<String>(
                    value: choice,
                    child: Text(nameOf(choice, context), style: style)))
                .toList(),
            onChanged: onChanged,
          ),
        ),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        Text(getTranslated(help, context) ?? '',
            style: robotoRegular.copyWith(
                fontSize: Dimensions.fontSizeSmall,
                color: Theme.of(context).hintColor)),
      ]),
    );
  }
}
