import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_niche_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/features/control_tower/domain/models/control_tower_models.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The front of the shop with a window for each of its parts. Where nothing stands open the window lies
/// calm, where something does it is lit and shows how much; a touch leaves only what belongs to it.
class PartsOfTheShopWidget extends StatelessWidget {
  const PartsOfTheShopWidget(
      {super.key,
      required this.health,
      required this.chosen,
      required this.onChosen});

  static const int _inALine = 4;

  final List<DomainHealthModel> health;
  final String? chosen;
  final ValueChanged<String?> onChosen;

  @override
  Widget build(BuildContext context) => Column(children: <Widget>[
        LavkooSectionTitleWidget(
            title: getTranslated('parts_of_the_shop', context)!,
            padding: const EdgeInsets.only(top: 26, bottom: 12)),
        for (int first = 0; first < health.length; first += _inALine)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              spacing: 10,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (int at = first; at < first + _inALine; at++)
                  Expanded(
                      child: at < health.length
                          ? _window(context, health[at])
                          : const SizedBox.shrink()),
              ],
            ),
          ),
      ]);

  Widget _window(BuildContext context, DomainHealthModel part) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String name =
        getTranslated('domain_${part.domain}', context) ?? part.domain;
    final bool isOpen = part.open > 0;

    return Semantics(
      button: isOpen,
      selected: chosen == part.domain,
      label: '$name، '
          '${isOpen ? '${getTranslated('open_issues', context)} ${part.open}' : getTranslated('nothing_open', context)}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(40),
        highlightColor: Colors.transparent,
        onTap: isOpen
            ? () {
                LavkooHaptics.selection();
                onChosen(chosen == part.domain ? null : part.domain);
              }
            : null,
        child: Column(spacing: 7, children: <Widget>[
          LavkooNicheWidget(
            height: 88,
            isChosen: chosen == part.domain,
            glow: isOpen ? palette.accent : null,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: 5,
              children: <Widget>[
                Icon(_picture(part.domain),
                    size: 24, color: isOpen ? palette.text : palette.mutedText),
                SizedBox(
                  height: 32,
                  child: isOpen
                      ? Text('${part.open}',
                          style: LavkooType.figure(20,
                              weight: 500,
                              color: part.state == 'critical'
                                  ? palette.warning
                                  : palette.text))
                      : Icon(Icons.check_rounded,
                          size: 18, color: palette.successMark),
                ),
              ],
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(name,
                style: LavkooType.small.copyWith(
                    color: isOpen ? palette.text : palette.mutedText)),
          ),
        ]),
      ),
    );
  }

  static IconData _picture(String part) => switch (part) {
        'orders' => Icons.shopping_bag_outlined,
        'inventory' => Icons.inventory_2_outlined,
        'catalog' => Icons.edit_note_rounded,
        'pricing' => Icons.sell_outlined,
        'returns' => Icons.assignment_return_outlined,
        'shipping' => Icons.local_shipping_outlined,
        'finance' => Icons.account_balance_wallet_outlined,
        _ => Icons.link_rounded,
      };
}
