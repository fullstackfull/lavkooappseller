import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_tick_tiles_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Rights that can be given, by the kind of work they belong to. The kinds are the server's, so that the
/// form never falls behind what the platform knows.
class RightsToTickWidget extends StatelessWidget {
  const RightsToTickWidget({
    super.key,
    required this.kinds,
    required this.chosen,
    required this.onChanged,
  });

  final Map<String, List<String>> kinds;
  final Set<String> chosen;
  final void Function(String right, bool isGiven) onChanged;

  static const Map<String, IconData> _icons = <String, IconData>{
    'products': Icons.shopping_basket_outlined,
    'orders': Icons.description_outlined,
    'inventory': Icons.inventory_2_outlined,
    'promotions': Icons.sell_outlined,
    'finance': Icons.payments_outlined,
    'reviews': Icons.star_outline_rounded,
    'settings': Icons.storefront_outlined,
  };

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final MapEntry<String, List<String>> kind in kinds.entries)
            if (kind.value.isNotEmpty) ...<Widget>[
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 4, bottom: 10),
                child: Text(getTranslated(kind.key, context)!,
                    style: LavkooType.label
                        .copyWith(color: LavkooPalette.of(context).secondText)),
              ),
              LavkooTickTilesWidget(ticks: <LavkooTick>[
                for (final String right in kind.value)
                  LavkooTick(
                    name: getTranslated(right, context)!,
                    icon: _icons[kind.key] ?? Icons.key_outlined,
                    isOn: chosen.contains(right),
                    onChanged: (bool isGiven) => onChanged(right, isGiven),
                  ),
              ]),
              const SizedBox(height: 18),
            ],
        ],
      );
}
