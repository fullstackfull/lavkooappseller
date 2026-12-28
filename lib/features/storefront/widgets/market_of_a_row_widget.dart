import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_list_field_widget.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/markets_on_offer.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_name_widget.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Which market a bank account or a document of the shop is for. It draws nothing where there is nothing to choose.
class MarketOfARowWidget extends StatelessWidget {
  final MarketsOnOffer? offered;
  final String? chosen;
  final ValueChanged<String?> onChanged;

  /// The language key of the line that says what the choice does.
  final String help;

  /// What is wrong with the choice, in the place of [help] until it is put right.
  final String? fault;

  const MarketOfARowWidget(
      {super.key,
      required this.offered,
      required this.chosen,
      required this.onChanged,
      required this.help,
      this.fault});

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

    return LavkooFieldWidget(
      name: getTranslated('market', context) ?? '',
      note: getTranslated(help, context),
      fault: fault,
      child: LavkooListFieldWidget<String>(
        leadingOf: (String choice) => MarketFlagWidget(code: choice),
        choices: <String, String>{for (final String choice in offered.choices) choice: nameOf(choice, context)},
        chosen: chosen,
        hint: getTranslated('choose_the_market', context),
        onChosen: onChanged,
      ),
    );
  }
}
